import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/database/app_database.dart' show LocalRecording;
import '../../../../core/errors/app_exception.dart'
    show ConflictException, ValidationException;
import '../../../../core/network/error_boundary.dart' show guard;
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../core/platform/file_source.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/utils/recording_title.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/services/confirmation_draft_store.dart';
import '../../data/services/direct_recording_uploader.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/server_recording.dart';
import '../../domain/entities/update_recording_request.dart';
import '../../domain/own_server_recording.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_detail_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recording_session_state.dart';
import '../notifiers/recordings_list_notifier.dart';
import '../widgets/classify_recording_dialog.dart' show ClassifyResult;

typedef SaveRecordingTarget = RecordingResult;

const _automaticTitleCreates = 3;
const _changeTimeout = Duration(seconds: 30);
const _changeRefused = ValidationException(code: 'recording_change_refused');

final recordingClockProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

class SaveRecordingState {
  const SaveRecordingState({
    this.storytellerId,
    this.description = '',
    this.genreId,
    this.subcategoryId,
    this.registerId,
    this.title = '',
    this.classifying = false,
    this.sending = false,
    this.discarding = false,
    this.sentPercent = 0,
    this.stoppedAt,
  });

  final String? storytellerId;
  final String description;
  final String? genreId;
  final String? subcategoryId;
  final String? registerId;
  final String title;
  final bool classifying;
  final bool sending;
  final bool discarding;
  final int sentPercent;
  final int? stoppedAt;

  SaveRecordingState copyWith({
    String? storytellerId,
    String? description,
    String? genreId,
    String? subcategoryId,
    String? registerId,
    bool clearGenreId = false,
    bool clearSubcategoryId = false,
    bool clearRegisterId = false,
    String? title,
    bool? classifying,
    bool? sending,
    bool? discarding,
    int? sentPercent,
    int? stoppedAt,
    bool clearStoppedAt = false,
  }) => SaveRecordingState(
    storytellerId: storytellerId ?? this.storytellerId,
    description: description ?? this.description,
    genreId: clearGenreId ? null : (genreId ?? this.genreId),
    subcategoryId: clearSubcategoryId
        ? null
        : (subcategoryId ?? this.subcategoryId),
    registerId: clearRegisterId ? null : (registerId ?? this.registerId),
    title: title ?? this.title,
    classifying: classifying ?? this.classifying,
    sending: sending ?? this.sending,
    discarding: discarding ?? this.discarding,
    sentPercent: sentPercent ?? this.sentPercent,
    stoppedAt: clearStoppedAt ? null : (stoppedAt ?? this.stoppedAt),
  );

  bool get canSave =>
      storytellerId != null && isDescriptionSufficient(description);
}

final saveRecordingProvider = NotifierProvider.autoDispose
    .family<SaveRecordingNotifier, SaveRecordingState, SaveRecordingTarget>(
      SaveRecordingNotifier.new,
    );

class SaveRecordingNotifier
    extends AutoDisposeFamilyNotifier<SaveRecordingState, SaveRecordingTarget> {
  static const _drafts = ConfirmationDraftStore();

  bool _busy = false;
  final _sentTitles = <String>[];
  bool _touched = false;
  String? _owner;
  String? _savedId;

  @override
  SaveRecordingState build(SaveRecordingTarget arg) {
    _owner = ref.read(authNotifierProvider).currentUser?.id;
    unawaited(_restore());
    return const SaveRecordingState();
  }

  void markDiscarding({required bool on}) =>
      state = state.copyWith(discarding: on);

  Future<void> _restore() async {
    final owner = _owner;
    if (owner == null) return;
    final draft = await _drafts.read(owner, arg.filePath);
    if (_sentTitles.isEmpty) _sentTitles.addAll(draft?.sentTitles ?? const []);
    if (draft != null && !_touched) {
      state = SaveRecordingState(
        storytellerId: draft.storytellerId,
        description: draft.description,
        genreId: draft.genreId,
        subcategoryId: draft.subcategoryId,
        registerId: draft.registerId,
        title: ref.read(isWebPlatformProvider) ? draft.title : '',
      );
    }
    final stoppedAt = await _stoppedAt();
    if (!state.sending) state = state.copyWith(stoppedAt: stoppedAt);
  }

  Future<List<LocalRecording>> stoppedSends() async {
    final sends = await ref
        .read(localRecordingRepositoryProvider)
        .getPendingWebUploads();
    return [
      for (final r in sends)
        if (r.localFilePath == arg.filePath && r.userId == _owner) r,
    ];
  }

  Future<int?> _stoppedAt() async {
    final stopped = (await stoppedSends()).lastOrNull;
    if (stopped == null) return null;
    final size = stopped.fileSizeBytes;
    return size > 0 ? stopped.uploadedBytes * 100 ~/ size : 0;
  }

  void choose(String storytellerId) =>
      _change(state.copyWith(storytellerId: storytellerId));

  void describe(String text) => _change(state.copyWith(description: text));

  void chooseGenre(String? id) {
    if (id == state.genreId) return;
    _change(
      state.copyWith(
        genreId: id,
        clearGenreId: id == null,
        clearSubcategoryId: true,
      ),
    );
  }

  void chooseSubcategory(String? id) => _change(
    state.copyWith(subcategoryId: id, clearSubcategoryId: id == null),
  );

  void chooseRegister(String? id) =>
      _change(state.copyWith(registerId: id, clearRegisterId: id == null));

  void retitle(String text) => _change(state.copyWith(title: text));

  void pickGenre(String genreId) => state = state.copyWith(genreId: genreId);

  void _change(SaveRecordingState next) {
    _touched = true;
    state = next;
    unawaited(_keepDraft());
  }

  Future<void> _keepDraft() async {
    final owner = _owner;
    if (owner == null) return;
    final reporter = ref.read(errorReporterProvider);
    try {
      await _drafts.write(
        owner,
        arg.filePath,
        ConfirmationDraft(
          title: state.title,
          description: state.description,
          storytellerId: state.storytellerId,
          genreId: state.genreId,
          subcategoryId: state.subcategoryId,
          registerId: state.registerId,
          sentTitles: _sentTitles,
        ),
      );
    } on Object catch (error, stack) {
      reporter.reportError(error, stack);
    }
  }

  Future<void> save({required String locale}) async {
    if (_busy || !state.canSave) return;
    _busy = true;
    state = state.copyWith(sending: true, sentPercent: 0, clearStoppedAt: true);
    try {
      await _write(locale);
    } catch (_) {
      _busy = false;
      state = state.copyWith(sending: false);
      state = state.copyWith(stoppedAt: await _stoppedAt());
      rethrow;
    }
  }

  Future<void> _write(String locale) async {
    final result = arg;
    final interrupted = ref.read(interruptedSessionsNotifierProvider.notifier);
    final projectId = ref.read(projectNotifierProvider).activeProject?.id ?? '';
    final repo = ref.read(localRecordingRepositoryProvider);
    final sync = ref.read(syncNotifierProvider.notifier);
    final list = ref.read(recordingsListNotifierProvider.notifier);
    final userId = ref.read(authNotifierProvider).currentUser?.id;
    final sessionId = result.sessionId;
    final (title: dated, :startedAt, :kept) = await recording(locale);
    final typed = state.title.trim();
    final title = typed.isEmpty ? dated : typed;
    final web = ref.read(isWebPlatformProvider);
    final automatic = typed.isEmpty
        ? defaultRecordingTitle(locale: locale, now: startedAt)
        : null;
    final savedAt = web ? startedAt : DateTime.now();
    final id =
        '${savedAt.millisecondsSinceEpoch}_${kUnclassifiedGenreId.hashCode}';

    final (:genreId, :subcategoryId) = _listedClassification();
    final local = LocalRecordingEntity(
      id: id,
      projectId: projectId,
      genreId: genreId,
      subcategoryId: subcategoryId,
      registerId: state.registerId,
      storytellerId: state.storytellerId,
      userId: userId,
      title: title,
      automaticTitle: automatic,
      description: state.description.trim(),
      durationSeconds: result.durationSeconds,
      fileSizeBytes: await file_ops.fileLength(result.filePath),
      format: result.format,
      localFilePath: result.filePath,
      recordedAt: savedAt,
      uploadStatus: 'local',
      cleaningStatus: 'none',
      createdAt: savedAt,
      retryCount: 0,
      uploadedBytes: 0,
    );
    await repo.saveRecording(
      web ? await _send(local, title, automatic) : local,
    );
    if (kept && sessionId != null) {
      await interrupted.confirmRecovery(
        sessionId,
        keepPath: result.filePath,
        durationSeconds: result.durationSeconds,
      );
    }
    final owner = _owner;
    if (owner != null) await _drafts.clear(owner, result.filePath);
    _savedId = id;
    if (web) await file_ops.deleteFile(result.filePath);
    unawaited(list.fetchRecordings());
    unawaited(sync.processQueue());
  }

  ({String genreId, String subcategoryId}) _listedClassification() {
    const none = (
      genreId: kUnclassifiedGenreId,
      subcategoryId: kUnclassifiedSubcategoryId,
    );
    final chosen = state.genreId;
    if (chosen == null) return none;
    final genres = ref.read(genreNotifierProvider).genres;
    final genre = genres.where((g) => g.id == chosen).firstOrNull;
    if (genre == null && genres.isNotEmpty) return none;
    final subcategory = state.subcategoryId;
    final listed = genre?.subcategories.any((s) => s.id == subcategory) ?? true;
    return (
      genreId: chosen,
      subcategoryId: listed && subcategory != null
          ? subcategory
          : kUnclassifiedSubcategoryId,
    );
  }

  Future<LocalRecordingEntity> _send(
    LocalRecordingEntity recording,
    String title,
    String? automatic,
  ) async {
    final bytes = await file_ops.readFileBytes(recording.localFilePath);
    if (bytes.isEmpty) {
      throw const ValidationException(field: 'audio', code: 'recording_empty');
    }
    DirectUploadMetadata create(String title) => DirectUploadMetadata(
      projectId: recording.projectId,
      genreId: recording.genreId,
      subcategoryId: recording.subcategoryId ?? kUnclassifiedSubcategoryId,
      registerId: recording.registerId,
      storytellerId: recording.storytellerId,
      userId: recording.userId,
      title: title,
      description: recording.description,
      durationSeconds: recording.durationSeconds,
      fileSizeBytes: bytes.length,
      format: recording.format,
      recordedAt: recording.recordedAt,
    );
    var held = await _sentBefore(create);
    String? serverId;
    final refused = <String>{};
    for (var attempts = 1; serverId == null; attempts++) {
      final kept = held?.title;
      if (automatic != null &&
          kept != null &&
          isAutomaticTitle(kept, automatic)) {
        title = kept;
      }
      final meta = create(title);
      _sentTitles
        ..remove(title)
        ..add(title);
      await _keepDraft();
      try {
        final found = held;
        if (found != null) await _bringInLine(found, meta);
        serverId = found != null && isFinishedRecording(found)
            ? found.id
            : await _upload(
                FileSource.fromBytes(
                  bytes,
                  name: recording.localFilePath,
                  storageKey: recording.localFilePath,
                ),
                meta,
              );
      } on ConflictException catch (e) {
        if (!isDuplicateRecordingTitle(e)) rethrow;
        if (held == null) {
          held = await _ownFinished(meta);
          if (held != null) continue;
        }
        if (automatic == null || attempts >= _automaticTitleCreates) rethrow;
        refused.add(title);
        var at = title == automatic
            ? recording.recordedAt
            : ref.read(recordingClockProvider)();
        while (refused.contains(title)) {
          title = recordingTitleWithSeconds(automatic, at);
          at = at.add(const Duration(seconds: 1));
        }
      }
    }
    await ref
        .read(localRecordingRepositoryProvider)
        .deleteRecording(webShadowRecordingId(serverId));
    return recording.copyWith(
      serverId: serverId,
      title: title,
      uploadStatus: 'uploaded',
      localFilePath: '',
      fileSizeBytes: bytes.length,
    );
  }

  Future<String> _upload(FileSource source, DirectUploadMetadata meta) async {
    var unsaved = false;
    final serverId = await ref
        .read(directRecordingUploaderProvider)
        .upload(
          source: source,
          meta: meta,
          onProgress: (sent, total) => state = state.copyWith(
            sentPercent: total > 0 ? sent * 100 ~/ total : 0,
          ),
          onDetailsNotSaved: () => unsaved = true,
        );
    if (unsaved) throw _changeRefused;
    return serverId;
  }

  OwnRecordingClaim _claim(DirectUploadMetadata meta) => OwnRecordingClaim(
    projectId: meta.projectId,
    title: meta.title,
    userId: meta.userId,
    recordedAt: meta.recordedAt,
    fileSizeBytes: meta.fileSizeBytes,
  );

  Future<ServerRecording?> _ownFinished(DirectUploadMetadata meta) =>
      findOwnFinishedRecording(
        ref.read(recordingApiRepositoryProvider),
        _claim(meta),
      );

  Future<ServerRecording?> _sentBefore(
    DirectUploadMetadata Function(String title) create,
  ) async {
    for (final title in _sentTitles.reversed) {
      final held = await findOwnSentRecording(
        ref.read(recordingApiRepositoryProvider),
        _claim(create(title)),
      );
      if (held != null) return held;
    }
    return null;
  }

  Future<void> _bringInLine(
    ServerRecording held,
    DirectUploadMetadata meta,
  ) async {
    if (held.title == meta.title &&
        held.description == meta.description &&
        held.genreId == meta.genreId &&
        held.subcategoryId == meta.subcategoryId &&
        held.registerId == meta.registerId &&
        held.storytellerId == meta.storytellerId) {
      return;
    }
    final UpdateRecordingOutcome outcome;
    try {
      outcome = await guard(
        () => ref
            .read(recordingApiRepositoryProvider)
            .updateRecording(
              held.id,
              UpdateRecordingRequest(
                title: meta.title,
                description: meta.description,
                genreId: meta.genreId,
                subcategoryId: meta.subcategoryId,
                registerId: meta.registerId,
                clearRegister: meta.registerId == null,
                storytellerId: meta.storytellerId,
              ),
            )
            .timeout(_changeTimeout),
      );
    } on ConflictException {
      throw const ConflictException(code: kDuplicateRecordingTitleCode);
    }
    if (!outcome.success) {
      throw _changeRefused;
    }
  }

  Future<RecordingMutationResult> classify({
    required String genreId,
    String? subcategoryId,
    String? registerId,
  }) async {
    final id = _savedId;
    if (id == null || state.classifying) return RecordingMutationResult.failed;
    state = state.copyWith(classifying: true);
    final list = ref.read(recordingsListNotifierProvider.notifier);
    try {
      final recording = await ref
          .read(localRecordingRepositoryProvider)
          .getRecordingEntityById(id);
      if (recording == null) return RecordingMutationResult.failed;
      final detail = recordingDetailProvider(recording.id);
      final kept = ref.listen(detail, (_, _) {});
      try {
        final outcome = await ref
            .read(detail.notifier)
            .classify(
              recording,
              ClassifyResult(
                genreId: genreId,
                subcategoryId: subcategoryId,
                registerId: registerId,
              ),
            );
        unawaited(list.fetchRecordings());
        return outcome;
      } finally {
        kept.close();
      }
    } finally {
      state = state.copyWith(classifying: false);
    }
  }

  Future<({String title, DateTime startedAt, bool kept})> recording(
    String locale,
  ) async {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id ?? '';
    final recordings = ref.read(localRecordingRepositoryProvider);
    final sessions = ref.read(recordingSessionRepositoryProvider);
    final sessionId = arg.sessionId;
    final session = sessionId == null
        ? null
        : await sessions.getById(sessionId);
    final existing = await recordings.getAllRecordings(projectId);
    final startedAt = session?.startedAt ?? DateTime.now();
    return (
      title: defaultRecordingTitle(
        locale: locale,
        now: startedAt,
        existing: [
          for (final r in existing)
            if (r.localFilePath != arg.filePath) r.title,
        ],
      ),
      startedAt: startedAt,
      kept: session?.status == 'crashed',
    );
  }
}
