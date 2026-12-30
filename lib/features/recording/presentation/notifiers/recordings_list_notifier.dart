import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../core/util/bounded_concurrency.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../sync/data/providers.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/local_recording_to_entity.dart';
import '../../data/providers.dart';
import '../../data/repositories/local_recording_repository.dart';
import '../../data/server_to_local_recording.dart';
import '../../data/services/audio_path_resolver.dart';
import '../../data/services/recording_trash.dart';
import '../../data/shown_to.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/pending_metadata_field.dart';
import '../../domain/entities/recording_filter.dart';
import '../../domain/entities/server_recording.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../../domain/server_deletion_policy.dart';
import '../trim_load_error.dart';
import 'recording_session_notifier.dart';
import 'recordings_list_state.dart';

/// Outcome of [RecordingsListNotifier.deleteRecording], so the screen can pick
/// the right snackbar without re-deriving it from an exception.
enum DeleteRecordingResult { ok, alreadyGone, forbidden, failed }

const _pageSize = 50;

/// Confirmations run in parallel up to this many at once; the deletions they
/// authorise stay serial.
const _confirmDeletedConcurrency = 6;

const _searchPause = Duration(milliseconds: 300);

final recordingsListNotifierProvider =
    NotifierProvider<RecordingsListNotifier, RecordingsListState>(
      RecordingsListNotifier.new,
    );

typedef _Question = ({
  String projectId,
  String? viewer,
  RecordingFilter filter,
  bool anyMissing,
  String search,
});

typedef _Undoable = ({
  LocalRecording row,
  ({String trashed, String path})? file,
});

typedef _FetchResult = ({
  List<LocalRecordingEntity> merged,
  bool hasMore,
  int serverOffset,
});

class RecordingsListNotifier extends Notifier<RecordingsListState> {
  RecordingApiRepository get _apiRepo =>
      ref.read(recordingApiRepositoryProvider);
  LocalRecordingRepository get _localRepo =>
      ref.read(localRecordingRepositoryProvider);

  int _serverOffset = 0;
  // Bumped on each fetchRecordings; a fetch/loadMore whose generation no longer
  // matches discards its result instead of clobbering a newer fetch.
  int _fetchGeneration = 0;
  (String, String?)? _numbersAsked;
  // Every server id the current sweep has seen, stamped with the project it
  // was collected under. Null while there is no sweep worth finishing.
  ({String projectId, Set<String> serverIds})? _sweep;
  _Question? _answered;
  final Map<String, int> _deletedAtGeneration = {};
  final Map<String, _Undoable> _undoable = {};
  final Map<String, Future<DeleteRecordingResult>> _trashing = {};
  int _previewAsk = 0;
  Timer? _searchWait;
  String _asked = '';
  ({_Question question, List<LocalRecordingEntity> pages})? _unsearched;

  @override
  RecordingsListState build() {
    // The outbox is a table this notifier does not own, and the mark it drives
    // has to clear itself when the drain settles an edit. Following the data is
    // what makes that happen: the alternative on offer was to refetch on a
    // timestamp, and the timestamp the list already refetches on
    // (`lastSyncAt`) deliberately stays unwritten when the Wi-Fi gate holds the
    // uploads back — it asserts the upload queue ran, and there it did not.
    // Reusing it for this would put back the state lie ENG-355 removed, and
    // minting a second one would leave the mark trailing whatever pulse
    // happened to fire.
    //
    // Not `fireImmediately`: the callback writes `state`, which cannot be
    // touched while `build` is still returning the first one. Nothing is lost,
    // because every path that produces recordings reads the outbox itself.
    ref.listen(metadataOutboxProvider, (_, next) {
      // Two different failures hide behind one silent screen. Not having
      // answered yet is a start-up race that resolves itself, and staying quiet
      // through it is right. A broken stream is permanent, and quiet is all it
      // used to be: the marks would simply never appear, for the lifetime of
      // the app, with nothing anywhere saying why. That is the same silent
      // failure this ticket exists to abolish, one layer down.
      //
      // So: still no alarm on screen — a mark the user cannot act on is worse
      // than none — but the failure is reported, the way every other unexpected
      // error in this notifier has been since ENG-102.
      final error = next.error;
      if (error != null) {
        _reportUnexpected(error, next.stackTrace ?? StackTrace.current);
      }
      _remarkDevice();
      unawaited(_rereadDevice());
    });
    ref.listen(unsettledUploadsProvider, (previous, next) {
      _remarkDevice();
      unawaited(_rereadSettled(previous?.valueOrNull, next.valueOrNull));
    });
    ref.listen(owedOriginalsProvider, (_, _) => _dropOwedOriginals());
    ref.listen(
      projectNotifierProvider.select((s) => s.activeProject?.id),
      (_, _) => unawaited(fetchRecordings()),
    );
    ref.onDispose(() => _searchWait?.cancel());
    return const RecordingsListState();
  }

  /// The outbox as of now, or null while the stream has yet to answer — or if
  /// it failed. Either way whatever the entity already carries stands, which
  /// for a local row is the same columns read a moment earlier and for a
  /// server-converted one is no mark at all. Falling silent is the right way
  /// for this to break: a mark the user cannot act on is worse than none, the
  /// same reason an unrecognised status renders nothing.
  Map<String, MetadataOutboxEntry>? get _outbox =>
      ref.read(metadataOutboxProvider).valueOrNull;

  String? get _viewer => ref.read(authNotifierProvider).currentUser?.id;

  Map<String, UnsettledUpload> get _unsettled =>
      ref.read(unsettledUploadsProvider).valueOrNull ?? const {};

  Set<String> get _owedOriginals =>
      ref.read(owedOriginalsProvider).valueOrNull ?? const {};

  void _dropOwedOriginals() {
    final owed = _owedOriginals;
    if (!state.recordings.any((r) => owed.contains(r.serverId))) return;
    state = state.copyWith(
      recordings: _withoutDeleted(state.recordings, _fetchGeneration),
    );
  }

  List<LocalRecordingEntity> _withDevice(List<LocalRecordingEntity> list) {
    final owed = _outbox;
    final unsettled = _unsettled;
    return [
      for (final r in list)
        _withUnsettledUpload(
          _withOwedClassification(owed == null ? r : _withOutbox(r, owed)),
          unsettled,
        ),
    ];
  }

  /// What the person answered, on the server's copy that still holds the old
  /// answer: the page reads the device's genre and way of speaking for the
  /// fields the row owes, so the list has to as well.
  static bool _owesClassification(LocalRecordingEntity r) =>
      r.metadataSyncStatus == MetadataSyncStatus.pending &&
      (r.pendingMetadataFields.contains(PendingMetadataField.genre) ||
          r.pendingMetadataFields.contains(PendingMetadataField.register));

  LocalRecordingEntity _withOwedClassification(LocalRecordingEntity r) {
    if (!_owesClassification(r)) return r;
    final device = state.device
        .where((d) => d.id != r.id && d.serverId == r.serverId)
        .firstOrNull;
    if (device == null) return r;
    final owed = r.pendingMetadataFields;
    return r.copyWith(
      genreId: owed.contains(PendingMetadataField.genre)
          ? device.genreId
          : r.genreId,
      registerId: owed.contains(PendingMetadataField.register)
          ? device.registerId
          : r.registerId,
    );
  }

  Future<void> _rereadDevice() async {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId == null || _onWeb) return;
    if (!state.recordings.any(_owesClassification)) return;
    await _readDevice(projectId, _fetchGeneration);
    _remarkDevice();
  }

  void _remarkDevice() =>
      _write(_withDevice(state.recordings), _withDevice(state.device));

  void _write(
    List<LocalRecordingEntity> recordings,
    List<LocalRecordingEntity> device,
  ) {
    // `RecordingsListState` compares by identity, so any write here notifies
    // and the screen rebuilds every card. A Drift `watch` re-runs on writes
    // that have nothing to do with the outbox, and while `.distinct` stops the
    // ones that change nothing, a tick that settles *another* recording still
    // arrives — and would cost this list a full rebuild for a row it does not
    // show. This is what makes `_withOutbox` returning the original worth
    // anything.
    final listChanged = _differ(recordings, state.recordings);
    final deviceChanged = _differ(device, state.device);
    if (!listChanged && !deviceChanged) return;
    state = state.copyWith(
      recordings: listChanged ? recordings : null,
      device: deviceChanged ? device : null,
    );
  }

  Future<void> _rereadSettled(
    Map<String, UnsettledUpload>? before,
    Map<String, UnsettledUpload>? now,
  ) async {
    if (before == null || now == null) return;
    final settled = {
      for (final r in [...state.recordings, ...state.device])
        if (r.serverUploadStatus == null &&
            before.containsKey(r.id) &&
            !now.containsKey(r.id))
          r.id,
    };
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (settled.isEmpty || projectId == null) return;
    final gen = _fetchGeneration;
    final local = await _loadLocal(projectId) ?? const <LocalRecordingEntity>[];
    if (gen != _fetchGeneration) return;
    final rows = {
      for (final r in local)
        if (settled.contains(r.id) && !_unsettled.containsKey(r.id)) r.id: r,
    };
    List<LocalRecordingEntity> reread(List<LocalRecordingEntity> list) => [
      for (final r in list) r.serverUploadStatus == null ? rows[r.id] ?? r : r,
    ];
    _write(reread(state.recordings), reread(state.device));
  }

  static bool _differ(
    List<LocalRecordingEntity> next,
    List<LocalRecordingEntity> held,
  ) {
    for (var i = 0; i < next.length; i++) {
      if (!identical(next[i], held[i])) return true;
    }
    return false;
  }

  /// [recording] with the outbox's answer on it, rather than whatever the
  /// projection it came from happened to say.
  ///
  /// Absent from [owed] means `synced`: the map is the whole of what is owed,
  /// so a recording missing from it owes nothing. Returning the original when
  /// nothing changed keeps the list's identity stable, which is what stops a
  /// stream tick about some other recording from rebuilding every card.
  static LocalRecordingEntity _withOutbox(
    LocalRecordingEntity recording,
    Map<String, MetadataOutboxEntry> owed,
  ) {
    final serverId = recording.serverId;
    final entry =
        owed[recording.id] ?? (serverId == null ? null : owed[serverId]);
    final status = entry?.status ?? MetadataSyncStatus.synced;
    final fields = entry == null
        ? const <PendingMetadataField>{}
        : decodePendingMetadataFields(entry.fieldsJson);
    final unchanged =
        status == recording.metadataSyncStatus &&
        fields.length == recording.pendingMetadataFields.length &&
        fields.containsAll(recording.pendingMetadataFields);
    return unchanged
        ? recording
        : recording.copyWith(
            metadataSyncStatus: status,
            pendingMetadataFields: fields,
          );
  }

  /// The device's word on a resend put back on the server's copy of
  /// [recording]: a refused, queued or failed resend leaves the server row
  /// untouched, so the copy still says uploaded while the device holds an audio
  /// the server has not taken. The server's own status returns only once the
  /// device has nothing unsettled. A device row, which the server does not list
  /// before its audio is confirmed, follows the device's send the same way.
  static LocalRecordingEntity _withUnsettledUpload(
    LocalRecordingEntity recording,
    Map<String, UnsettledUpload> unsettled,
  ) {
    final serverStatus = recording.serverUploadStatus;
    final resend = unsettled[recording.id];
    if (resend == null) {
      if (serverStatus == null) return recording;
      return serverStatus == recording.uploadStatus &&
              recording.deviceId == null
          ? recording
          : recording.copyWith(
              uploadStatus: serverStatus,
              deviceId: null,
              uploadedBytes: 0,
              resumableSessionUri: null,
            );
    }
    final deviceId = serverStatus == null ? null : resend.deviceId;
    return resend.status == recording.uploadStatus &&
            deviceId == recording.deviceId &&
            resend.uploadedBytes == recording.uploadedBytes &&
            resend.resumableSessionUri == recording.resumableSessionUri
        ? recording
        : recording.copyWith(
            uploadStatus: resend.status,
            deviceId: deviceId,
            uploadedBytes: resend.uploadedBytes,
            resumableSessionUri: resend.resumableSessionUri,
          );
  }

  Future<void> fetchRecordings() async {
    _searchWait?.cancel();
    if (state.searchPending) state = state.copyWith(searchPending: false);
    final gen = ++_fetchGeneration;
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId == null) {
      state = state.copyWith(isLoading: false, isRefreshing: false);
      return;
    }

    final online = ref.read(syncNotifierProvider).isOnline;
    final question = (
      projectId: projectId,
      viewer: _viewer,
      filter: state.filter,
      anyMissing: state.view == RecordingsView.missing,
      search: state.searchQuery,
    );
    final answered = _answered;
    final sameProject = _numbersAsked == (projectId, _viewer);
    _numbersAsked = (projectId, _viewer);
    if (state.view == RecordingsView.waiting) {
      state = state.copyWith(
        device: sameProject ? null : const [],
        clearMissingOnServer: !sameProject || !online,
        clearAllOnServer: !sameProject || !online,
        clearUnnarrowed: !sameProject,
      );
      _askNumbers(projectId, gen, online: online);
      return;
    }
    _asked = online ? question.search : '';
    final held = answered == question && state.recordings.isNotEmpty;

    // Reset isLoadingMore here so a superseded in-flight loadMore that bails on
    // the generation check does not leave the flag stuck true.
    if (held) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: online,
        isLoadingMore: false,
      );
    } else {
      state = state.copyWith(
        recordings: const [],
        isLoading: true,
        isRefreshing: false,
        isLoadingMore: false,
        device: sameProject ? null : const [],
        clearMissingOnServer: !sameProject,
        clearAllOnServer: !sameProject,
        clearUnnarrowed: !sameProject,
      );
      final sameFilters =
          answered == null ||
          (answered.filter == question.filter &&
              answered.search == question.search);
      if (online && sameFilters) {
        unawaited(_showDevice(question, gen));
      }
    }

    _askNumbers(projectId, gen, online: online);

    if (!online) {
      final local = await _loadLocal(projectId);
      if (gen != _fetchGeneration) return;
      _serverOffset = 0;
      _answered = question;
      state = state.copyWith(
        recordings: _withoutDeleted(
          _withDevice(_withPagesHeld(question, local) ?? state.recordings),
          gen,
        ),
        isLoading: false,
        hasMore: false,
        // Offline is its own story, and the screen tells it differently.
        fetchFailed: false,
        searchAnswered: '',
        clearMissingOnServer: true,
        clearAllOnServer: true,
      );
      return;
    }

    try {
      final result = await _fetchAndMerge(projectId, gen);
      if (gen != _fetchGeneration) return;
      _serverOffset = result.serverOffset;
      _answered = question;
      state = state.copyWith(
        recordings: _withoutDeleted(result.merged, gen),
        isLoading: false,
        isRefreshing: false,
        hasMore: result.hasMore,
        fetchFailed: false,
        searchAnswered: question.search,
      );
      _keepUnsearched(question);
      _keepUnnarrowed(question);
    } catch (e, st) {
      _reportUnexpected(e, st);
      final local = await _loadLocal(projectId);
      if (gen != _fetchGeneration) return;
      _serverOffset = 0;
      _answered = question;
      state = state.copyWith(
        recordings: _withoutDeleted(
          held ? _heldWithDevice(local) : local ?? state.recordings,
          gen,
        ),
        isLoading: false,
        isRefreshing: false,
        hasMore: false,
        // The list that comes out of here is not an answer about the project.
        // Without this the screen cannot tell "nothing to do" from "I could
        // not find out", and it picks the reassuring one.
        fetchFailed: true,
        searchAnswered: '',
      );
    }
  }

  List<LocalRecordingEntity> _heldWithDevice(
    List<LocalRecordingEntity>? local,
  ) {
    final shown = {
      for (final r in state.recordings) ...[r.id, ?r.serverId],
    };
    return [
      ...state.recordings,
      for (final r in local ?? const <LocalRecordingEntity>[])
        if (!shown.contains(r.id) && !shown.contains(r.serverId)) r,
    ]..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  bool get _onWeb => ref.read(isWebPlatformProvider);

  void _askNumbers(String projectId, int gen, {required bool online}) {
    if (!_onWeb) unawaited(_readDevice(projectId, gen));
    if (online) unawaited(_askMissingOnServer(projectId, gen));
  }

  Future<void> _readDevice(String projectId, int gen) async {
    final device = await _loadLocal(projectId);
    if (gen != _fetchGeneration || device == null) return;
    state = state.copyWith(device: device);
  }

  Future<void> _askMissingOnServer(String projectId, int gen) async {
    final (missing, all) = await (
      _count(projectId, anyReviewFlag: true),
      _count(projectId, anyReviewFlag: false),
    ).wait;
    if (gen != _fetchGeneration) return;
    state = state.copyWith(
      missingOnServer: missing,
      clearMissingOnServer: missing == null,
      allOnServer: all,
      clearAllOnServer: all == null,
    );
  }

  Future<int?> _count(String projectId, {required bool anyReviewFlag}) async {
    try {
      return await _apiRepo.countRecordings(
        projectId,
        anyReviewFlag: anyReviewFlag,
      );
    } catch (e, st) {
      _reportUnexpected(e, st);
      return null;
    }
  }

  Future<void> _showDevice(_Question question, int gen) async {
    final device = await _loadLocal(question.projectId);
    if (gen != _fetchGeneration || !state.isLoading) return;
    if (device == null || state.copyWith(recordings: device).viewIsEmpty) {
      return;
    }
    _answered = question;
    state = state.copyWith(
      recordings: _withoutDeleted(device, gen),
      isLoading: false,
      isRefreshing: true,
    );
  }

  Future<void> loadMore() async {
    // Bail while a full fetchRecordings is in flight (isLoading or
    // isRefreshing): it will reset the list and _serverOffset on apply, so a
    // page fetched against the current offset would be stale and drop records.
    if (state.view == RecordingsView.waiting ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.isLoading ||
        state.isRefreshing) {
      return;
    }

    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId == null) return;

    if (!ref.read(syncNotifierProvider).isOnline) {
      state = state.copyWith(isLoadingMore: false);
      return;
    }

    final gen = _fetchGeneration;
    state = state.copyWith(isLoadingMore: true);

    try {
      final serverPage = await _apiRepo.listRecordings(
        projectId,
        offset: _serverOffset,
        limit: _pageSize,
        anyReviewFlag: state.view == RecordingsView.missing,
        filter: state.filter,
        search: _asked,
      );
      // A fetchRecordings started after us reset the list and offset; applying
      // this page now would append a stale page, so discard it.
      if (gen != _fetchGeneration) return;

      final hasMore = serverPage.length >= _pageSize;
      _serverOffset += serverPage.length;

      final erased = await _advanceSweep(
        projectId: projectId,
        page: serverPage,
        hasMore: hasMore,
        gen: gen,
      );
      if (gen != _fetchGeneration) return;

      final newPageIds = serverPage.map((s) => s.id).toSet();
      final existingIds = state.recordings.map((r) => r.id).toSet();
      final newServerAsLocal = _convertServerRecordings(
        serverPage,
      ).where((r) => !existingIds.contains(r.id)).toList();
      final currentRecordings =
          List<LocalRecordingEntity>.from(state.recordings)
            ..removeWhere(
              (r) => r.serverId != null && newPageIds.contains(r.serverId),
            )
            ..addAll(newServerAsLocal);

      currentRecordings.removeWhere((r) => erased.contains(r.id));

      state = state.copyWith(
        recordings: _withoutDeleted(_withDevice(currentRecordings), gen),
        isLoadingMore: false,
        hasMore: hasMore,
      );
      if (_answered case final question?) {
        _keepUnsearched(question);
        _keepUnnarrowed(question);
      }
    } catch (e, st) {
      _reportUnexpected(e, st);
      if (gen != _fetchGeneration) return;
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void _keepUnsearched(_Question question) {
    if (question.search.isNotEmpty) return;
    _unsearched = (
      question: question,
      pages: [
        for (final r in state.recordings)
          if (r.serverUploadStatus != null) r,
      ],
    );
  }

  void _keepUnnarrowed(_Question question) {
    if (question.filter != noRecordingFilter ||
        question.anyMissing ||
        question.search.isNotEmpty) {
      return;
    }
    state = state.copyWith(unnarrowed: state.recordings);
  }

  List<LocalRecordingEntity>? _withPagesHeld(
    _Question question,
    List<LocalRecordingEntity>? local,
  ) {
    final held = _unsearched;
    if (local == null ||
        held == null ||
        held.question !=
            (
              projectId: question.projectId,
              viewer: question.viewer,
              filter: question.filter,
              anyMissing: question.anyMissing,
              search: '',
            )) {
      return local;
    }
    final served = {for (final r in held.pages) r.id};
    return [...local.where((r) => !served.contains(r.serverId)), ...held.pages]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  void patchRecordingTitle(String recordingId, String title) {
    final updated = state.recordings
        .map((r) => r.id == recordingId ? r.copyWith(title: title) : r)
        .toList();
    state = state.copyWith(recordings: updated);
  }

  Future<DeleteRecordingResult> deleteRecording(
    LocalRecordingEntity recording,
  ) async {
    final serverId = recording.serverId;
    final keys = {recording.id, ?serverId};
    state = state.copyWith(leaving: {...state.leaving, ...keys});
    var result = DeleteRecordingResult.ok;
    try {
      if (serverId != null) {
        try {
          await _apiRepo.deleteRecording(serverId);
        } on ForbiddenException {
          return DeleteRecordingResult.forbidden;
        } catch (e, st) {
          _reportUnexpected(e, st);
          return DeleteRecordingResult.failed;
        }
        await _deleteFromDevice(recording);
      } else {
        result = await _putInTrash(recording);
        if (result == DeleteRecordingResult.failed) return result;
      }
      for (final key in keys) {
        _deletedAtGeneration[key] = _fetchGeneration;
      }
      _askNumbersAgain();
      return result;
    } finally {
      final held = state.unnarrowed;
      state = state.copyWith(
        recordings: _withoutDeleted(state.recordings, _fetchGeneration),
        unnarrowed: held == null
            ? null
            : _withoutDeleted(held, _fetchGeneration),
        leaving: state.leaving.difference(keys),
      );
    }
  }

  void _askNumbersAgain() {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId == null) return;
    _askNumbers(
      projectId,
      _fetchGeneration,
      online: ref.read(syncNotifierProvider).isOnline,
    );
  }

  Future<DeleteRecordingResult> _putInTrash(
    LocalRecordingEntity recording,
  ) async {
    final running = _trashing[recording.id];
    if (running != null) {
      final first = await running;
      return first == DeleteRecordingResult.ok
          ? DeleteRecordingResult.alreadyGone
          : first;
    }
    return _trashing[recording.id] = _trash(recording).whenComplete(() {
      _trashing.remove(recording.id);
    });
  }

  Future<DeleteRecordingResult> _trash(LocalRecordingEntity recording) async {
    ref.read(syncEngineProvider).stopUpload(recording.id);
    final row = await _localRepo.getRecordingById(recording.id);
    if (row == null) return DeleteRecordingResult.alreadyGone;
    if ((row.serverId ?? '').isNotEmpty) return DeleteRecordingResult.failed;
    final path = await resolveRecordingPath(row.localFilePath);
    final String? trashed;
    try {
      trashed = path == null
          ? null
          : await RecordingTrash.putInTrash(
              sourcePath: path,
              metadata: row.toJson(),
            );
    } on FileSystemException catch (e, st) {
      _reportUnexpected(e, st);
      return DeleteRecordingResult.failed;
    }
    final file = trashed == null ? null : (trashed: trashed, path: path!);
    if (!await _localRepo.deleteRecording(row.id)) {
      if (file != null) {
        await RecordingTrash.giveBackFile(file.trashed, to: file.path);
      }
      return DeleteRecordingResult.alreadyGone;
    }
    _undoable[row.id] = (row: row, file: file);
    return DeleteRecordingResult.ok;
  }

  Future<bool> undoDelete(String id) async {
    final held = _undoable.remove(id);
    if (held == null) return false;
    final file = held.file;
    if (file != null &&
        !await RecordingTrash.giveBackFile(file.trashed, to: file.path)) {
      return false;
    }
    final row = held.row.uploadStatus == 'uploading'
        ? held.row.copyWith(uploadStatus: 'local')
        : held.row;
    await _localRepo.insertRecording(row.toCompanion(false));
    _deletedAtGeneration.remove(id);
    final back = entityShownTo(row, _viewer);
    if (back != null) {
      state = state.copyWith(
        recordings: [
          for (final r in state.recordings)
            if (r.id != id) r,
          ..._withDevice([back]),
        ]..sort((a, b) => b.recordedAt.compareTo(a.recordedAt)),
      );
    }
    _askNumbersAgain();
    unawaited(fetchRecordings());
    return true;
  }

  // The list shows the server-converted copy (id == serverId, empty
  // localFilePath); a locally-created+uploaded row keeps its own local id.
  // Resolve the real local row so both it and its audio file are removed and
  // the row can't resurrect on the next merge.
  Future<void> _deleteFromDevice(LocalRecordingEntity recording) async {
    final serverId = recording.serverId;
    final localRow =
        await _localRepo.getRecordingById(recording.id) ??
        (serverId != null
            ? await _localRepo.getRecordingByServerId(serverId)
            : null);
    await _localRepo.deleteRecording(localRow?.id ?? recording.id);
    final path = localRow?.localFilePath ?? recording.localFilePath;
    if (path.isNotEmpty) {
      try {
        await file_ops.deleteFile(path);
      } on Exception catch (e, st) {
        // Best-effort: a missing/locked file must not abort the row delete.
        _reportUnexpected(e, st);
      }
    }
  }

  List<LocalRecordingEntity> _withoutDeleted(
    List<LocalRecordingEntity> list,
    int gen,
  ) {
    _deletedAtGeneration.removeWhere((_, deletedAt) => deletedAt < gen);
    final owed = _owedOriginals;
    if (_deletedAtGeneration.isEmpty && owed.isEmpty) return list;
    return [
      for (final r in list)
        if (!_deletedAtGeneration.containsKey(r.id) &&
            !_deletedAtGeneration.containsKey(r.serverId) &&
            !owed.contains(r.serverId))
          r,
    ];
  }

  Future<_FetchResult> _fetchAndMerge(String projectId, int gen) async {
    // Read the filters once, before the await, the way projectId already is:
    // what follows has to judge the response against the filters it was
    // actually requested with. Re-reading state afterwards lets a slow filtered
    // response be mistaken for a whole-project answer once the user clears the
    // filter, and the generation counter in the caller does not help — it
    // discards the stale list, not the deletes done on the way to building it.
    final filter = state.filter;
    final anyMissing = state.view == RecordingsView.missing;
    final search = state.searchQuery;

    final serverRecordings = await _apiRepo.listRecordings(
      projectId,
      offset: 0,
      limit: _pageSize,
      anyReviewFlag: anyMissing,
      filter: filter,
      search: search,
    );
    final localRecordings =
        (await _loadLocal(projectId)) ?? const <LocalRecordingEntity>[];

    final unfiltered =
        filter == noRecordingFilter && !anyMissing && search.isEmpty;
    final serverIds = {for (final s in serverRecordings) s.id};
    List<LocalRecordingEntity> onlyHere(List<LocalRecordingEntity> rows) => rows
        .where((r) => r.serverId == null || !serverIds.contains(r.serverId))
        .where(
          (r) =>
              unfiltered ||
              !serverHasRecording(
                serverId: r.serverId,
                uploadStatus: r.uploadStatus,
              ),
        )
        .toList();
    var localOnly = onlyHere(localRecordings);

    // This page is where a sweep begins, so a project past one page can heal
    // once pagination reaches the end instead of never (ENG-400). It is stamped
    // with the project it was collected under; a filtered fetch installs no
    // sweep, and a fetch a newer one already superseded installs nothing.
    if (gen == _fetchGeneration) {
      _sweep = unfiltered
          ? (projectId: projectId, serverIds: {...serverIds})
          : null;
    }

    // What follows decides who is *asked about*, not who is deleted — the
    // erase confirms every candidate individually. These conditions are what
    // keep that list short: under a filter, or with pages still to come, most
    // of the project is missing from the answer for reasons that have nothing
    // to do with deletion, and asking about all of it would be a request storm
    // against a server that already answered. An empty response is excluded on
    // top of that: a lost permission, a mis-scoped query and a genuinely empty
    // project are indistinguishable, so it is no reason to suspect anything.
    final sweptWholeProject =
        unfiltered &&
        serverRecordings.isNotEmpty &&
        serverRecordings.length < _pageSize;
    if (sweptWholeProject) {
      final erased = await _eraseDeletedOnServer(localOnly, gen: gen);
      localOnly = onlyHere(
        await _loadLocal(projectId) ?? localRecordings,
      ).where((r) => !erased.contains(r.id)).toList();
    }

    final merged = [...localOnly, ..._convertServerRecordings(serverRecordings)]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    return (
      merged: merged,
      hasMore: serverRecordings.length >= _pageSize,
      serverOffset: serverRecordings.length,
    );
  }

  /// Feeds a paginated page into the sweep [_fetchAndMerge] started and, once
  /// the sweep ends, hands what no page showed to [_eraseDeletedOnServer] as
  /// *candidates*. Returns the ids actually erased, so the caller can drop them
  /// from the list too.
  ///
  /// A project past one page never heals from the first page alone, which is
  /// the whole point of accumulating (ENG-400). What the accumulation is not is
  /// proof: neither set holds still across several round trips, so the union
  /// only narrows who gets asked about individually.
  Future<Set<String>> _advanceSweep({
    required String projectId,
    required List<ServerRecording> page,
    required bool hasMore,
    required int gen,
  }) async {
    final sweep = _sweep;
    // Another project's pages answer about other recordings, so they never join
    // this sweep. A filter is handled upstream: a filtered fetch installs no
    // sweep, so there is nothing here to feed. So is a newer fetch — it
    // installs a sweep of its own and the caller drops pages older than it.
    if (sweep == null || projectId != sweep.projectId) return const {};
    sweep.serverIds.addAll(page.map((s) => s.id));

    // Mid-pagination absence means nothing: the recording may be on a page
    // ahead. Only the last page closes the sweep.
    if (hasMore) return const {};
    _sweep = null;
    // Defence in depth, unreachable as written: page zero being empty ends the
    // pagination before any of this. A union of nothing is not an answer about
    // anything, the way an empty first page is not (see _fetchAndMerge).
    if (sweep.serverIds.isEmpty) return const {};

    final local = await _loadLocal(projectId) ?? const <LocalRecordingEntity>[];
    // A refresh landing while the local read was in flight means the caller
    // will discard our list, so this sweep has nothing left to do. Purely an
    // early-out: the erase cuts on the generation too, before each confirmation
    // and again before each delete, which is what actually keeps rows the
    // screen would go on showing from being deleted under it.
    if (gen != _fetchGeneration) return const {};
    return _eraseDeletedOnServer(
      local.where((r) => !sweep.serverIds.contains(r.serverId)).toList(),
      gen: gen,
    );
  }

  /// Drops the rows the server hard-deleted (row + audio file) and returns
  /// their ids.
  ///
  /// Missing from a listing is a suspicion, not a verdict. Neither set holds
  /// still while a sweep runs: an upload landing after page zero puts a live
  /// recording in a window already read, and a delete on the server shifts the
  /// offset window so the next page skips a row that is still there. Both end
  /// with a recording absent from every page and present on the server. So each
  /// candidate is confirmed individually before anything is destroyed — a
  /// listing can be stale or mis-windowed, a 404 for one id cannot.
  ///
  /// Only what the server acknowledged is a candidate at all
  /// ([serverHasRecording]), and since ENG-399 that gate no longer means
  /// the row is a redundant copy: a metadata edit made offline lives in the
  /// local row, and until the outbox drains it (ENG-403) this device holds the
  /// only copy of it — so a false positive costs the user's edits outright and
  /// not just a cached copy of the audio. The outbox narrowed that window; it
  /// did not close it, because the edit is owed for exactly as long as the
  /// device cannot reach the server, which is when a sweep is least reliable.
  ///
  /// When the deletion is real the pendency goes with the row, which is
  /// correct: the recording it described no longer exists, so there is nothing
  /// left to update.
  Future<Set<String>> _eraseDeletedOnServer(
    List<LocalRecordingEntity> candidates, {
    required int gen,
  }) async {
    final erasable = candidates
        .where(
          (r) => serverHasRecording(
            serverId: r.serverId,
            uploadStatus: r.uploadStatus,
          ),
        )
        .toList();
    if (erasable.isEmpty) return const {};

    // The confirmations fan out; the deletes stay serial. A server-side cleanup
    // of thirty recordings is thirty round trips, and this runs before the list
    // stops loading, on links where the client has no response timeout at all:
    // in series that is a spinner the length of thirty timeouts. Deleting is
    // local and cheap, so it keeps the one shape that is obviously correct —
    // one row at a time, one set built in one place.
    final confirmations = await mapBounded(
      erasable,
      _confirmDeletedConcurrency,
      (recording) async {
        // A refresh superseded this sweep: whatever is still queued costs
        // nothing and the next sweep will ask again.
        if (gen != _fetchGeneration) return (recording: recording, gone: false);
        return (
          recording: recording,
          gone: await _confirmDeletedOnServer(recording.serverId!),
        );
      },
    );

    final erased = <String>{};
    for (final confirmation in confirmations) {
      if (gen != _fetchGeneration) break;
      if (!confirmation.gone) continue;
      final recording = confirmation.recording;
      final removed = await _localRepo.deleteRecordingIfSent(
        recording.id,
        recording.serverId!,
      );
      if (!removed) continue;
      erased.add(recording.id);
      if (recording.localFilePath.isNotEmpty) {
        try {
          await file_ops.deleteFile(recording.localFilePath);
        } on Exception catch (e, st) {
          // Best-effort: a missing/locked file must not abort the row delete.
          _reportUnexpected(e, st);
        }
      }
    }
    return erased;
  }

  /// Asks the server about this one recording. Only a 404 confirms the delete;
  /// an answer, a refusal or an unreachable server all leave the row alone, the
  /// same reading RecordingDetailNotifier applies to a single recording.
  Future<bool> _confirmDeletedOnServer(String serverId) async {
    try {
      await _apiRepo.getRecording(serverId);
      return false;
    } catch (e, st) {
      if (isRecordingNotFound(e)) return true;
      // Not an answer about this recording, so the row stays — but the failure
      // is reported (ENG-102): an endpoint failing systematically would
      // otherwise switch healing off permanently and silently.
      _reportUnexpected(e, st);
      return false;
    }
  }

  /// The server's copy of each recording, with this device's outbox state put
  /// back on it.
  ///
  /// `serverRecordingToLocal` reports `synced` — truthfully, from the server's
  /// side, since the projection is not backed by a stored row. But the list
  /// shows this copy in place of the local one for every recording the server
  /// knows about, which is exactly the set that can owe an edit. Without this
  /// the mark would never appear at all once online.
  List<LocalRecordingEntity> _convertServerRecordings(
    List<ServerRecording> recordings,
  ) {
    return _withDevice([
      for (final s in recordings)
        localRecordingToEntity(serverRecordingToLocal(s)).copyWith(
          serverUploadStatus: s.uploadStatus,
          storytellerName: s.storytellerName,
        ),
    ]);
  }

  Future<List<LocalRecordingEntity>?> _loadLocal(String projectId) async {
    try {
      final viewer = _viewer;
      final rows = await _localRepo.getAllRecordings(projectId);
      return [for (final row in rows) ?entityShownTo(row, viewer)];
    } catch (e, st) {
      _reportUnexpected(e, st);
      return null;
    }
  }

  Future<void> setGenreFilter(String? genreId, {bool refresh = true}) async {
    if (genreId == null) {
      state = state.copyWith(clearGenreId: true);
    } else {
      state = state.copyWith(selectedGenreId: genreId);
    }
    if (refresh) await fetchRecordings();
  }

  Future<void> setSubcategoryFilter(
    String? subcategoryId, {
    bool refresh = true,
  }) async {
    if (subcategoryId == null || subcategoryId.isEmpty) {
      state = state.copyWith(clearSubcategoryId: true);
    } else {
      state = state.copyWith(selectedSubcategoryId: subcategoryId);
    }
    if (refresh) await fetchRecordings();
  }

  Future<void> setView(RecordingsView chosen, {bool refresh = true}) async {
    final view = chosen == RecordingsView.waiting && _onWeb
        ? RecordingsView.all
        : chosen;
    state = state.copyWith(view: view);
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (view != RecordingsView.waiting) {
      if (refresh) await fetchRecordings();
    } else if (projectId != null) {
      await _readDevice(projectId, _fetchGeneration);
    }
  }

  void setSearchQuery(String query) {
    _searchWait?.cancel();
    final asking = ref.read(syncNotifierProvider).isOnline ? query : '';
    final pending =
        state.view != RecordingsView.waiting &&
        asking != _asked &&
        asking.isNotEmpty;
    state = state.copyWith(searchQuery: query, searchPending: pending);
    if (state.view == RecordingsView.waiting) return;
    if (asking == _asked) return;
    if (asking.isEmpty) {
      unawaited(fetchRecordings());
    } else {
      _searchWait = Timer(_searchPause, fetchRecordings);
    }
  }

  Future<void> setStorytellerFilter(
    String? storytellerId, {
    bool refresh = true,
  }) async {
    if (storytellerId == null) {
      state = state.copyWith(clearStorytellerId: true);
    } else {
      state = state.copyWith(selectedStorytellerId: storytellerId);
    }
    if (refresh) await fetchRecordings();
  }

  Future<void> showOnlyStoryteller(String storytellerId) {
    state = state.copyWith(searchQuery: '', view: RecordingsView.all);
    return applyFilter((
      genreId: null,
      subcategoryId: null,
      storytellerId: storytellerId,
      userId: null,
      onlyNeedsCleaning: false,
    ));
  }

  Future<void> setUserFilter(String? userId) async {
    if (userId == null) {
      state = state.copyWith(clearUserId: true);
    } else {
      state = state.copyWith(selectedUserId: userId);
    }
    await fetchRecordings();
  }

  Future<void> clearAllFilters({bool clearSearch = false}) async {
    state = state.copyWith(searchQuery: clearSearch ? '' : state.searchQuery);
    await applyFilter(noRecordingFilter);
  }

  Future<void> applyFilter(RecordingFilter filter) async {
    state = state.withFilter(filter);
    await fetchRecordings();
  }

  Future<void> previewFilter(RecordingFilter filter) async {
    final ask = ++_previewAsk;
    state = state.copyWith(clearPreviewCount: true);
    final count = await _countMatching(filter);
    if (ask != _previewAsk) return;
    state = state.copyWith(
      previewCount: count,
      clearPreviewCount: count == null,
    );
  }

  Future<int?> _countMatching(RecordingFilter filter) async {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId == null) return null;
    final online = ref.read(syncNotifierProvider).isOnline;
    if (!online || state.view == RecordingsView.waiting) {
      return state.withFilter(filter).shownRecordings.length;
    }
    final local = await _loadLocal(projectId);
    if (local == null) return null;
    try {
      final onServer = await _apiRepo.countRecordings(
        projectId,
        anyReviewFlag: state.view == RecordingsView.missing,
        filter: filter,
        search: state.searchQuery,
      );
      final onlyHere = state
          .withFilter(filter)
          .copyWith(recordings: local.where(_unknownToServer).toList());
      return onServer + onlyHere.shownRecordings.length;
    } catch (e, st) {
      _reportUnexpected(e, st);
      return null;
    }
  }

  static bool _unknownToServer(LocalRecordingEntity r) =>
      (r.serverId ?? '').isEmpty ||
      (r.gcsUrl ?? '').isEmpty &&
          !serverHasRecording(
            serverId: r.serverId,
            uploadStatus: r.uploadStatus,
          );

  /// Puts every retryable failure back in the upload queue. Returns how many
  /// rows moved.
  ///
  /// Reset the whole batch first, then drain once. The per-row alternative,
  /// `SyncNotifier.resetAndRetry`, ends in `syncOne`, which takes the same
  /// `_isProcessing` guard `processQueue` does — calling it in a loop would
  /// fan out N passes for a guard that admits one, and the rest would be
  /// dropped silently.
  ///
  /// The drain is deliberately not awaited: it runs the uploads themselves, and
  /// the caller only needs to know the rows are queued. Nothing here needs the
  /// network — requeueing offline is still useful, because the rows then drain
  /// on their own once reachability returns.
  Future<int> retryFailedUploads() async {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    final userId = ref.read(authNotifierProvider).currentUser?.id;
    if (projectId == null || userId == null) return 0;

    final requeued = await _localRepo.requeueFailedUploads(projectId, userId);
    unawaited(ref.read(syncNotifierProvider.notifier).processQueue());
    await fetchRecordings();
    return requeued;
  }

  void _reportUnexpected(Object error, StackTrace stackTrace) {
    // 401 é sessão expirada esperada (tratada por refresh/login alhures);
    // só erros inesperados vão à telemetria.
    if (error is UnauthorizedException) return;
    ref.read(errorReporterProvider).reportError(error, stackTrace);
  }
}
