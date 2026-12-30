import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/app_exception.dart'
    show AppException, ConflictException, UnauthorizedException;
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../core/providers/http_client_provider.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../../../project/presentation/notifiers/member_notifier.dart';
import '../../../project/presentation/notifiers/stats_notifier.dart';
import '../../../storyteller/data/providers.dart' as storyteller_providers;
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../sync/data/pending_metadata_request.dart';
import '../../../sync/data/providers.dart' as sync_providers;
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/recording_heal_companion.dart';
import '../../data/repositories/local_recording_repository.dart';
import '../../data/server_to_local_recording.dart';
import '../../data/services/audio_downloader.dart';
import '../../data/services/audio_path_resolver.dart';
import '../../data/services/recording_file_importer.dart';
import '../../data/services/recording_trash.dart';
import '../../data/services/waveform_extractor.dart';
import '../../data/shown_to.dart';
import '../../data/use_cases/save_recording_description.dart';
import '../../data/use_cases/save_recording_title.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/local_recording_entity_classification.dart';
import '../../domain/entities/pending_metadata_field.dart';
import '../../domain/entities/review_flag.dart';
import '../../domain/entities/update_recording_request.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../../domain/server_deletion_policy.dart';
import '../trim_load_error.dart';
import 'recording_detail_state.dart';
import 'recordings_list_notifier.dart';
import 'replace_audio_outcome.dart';

class MoveCategoryResult {
  final String genreId;
  final String? subcategoryId;
  final String? registerId;
  final String? secondaryGenreId;
  final String? secondarySubcategoryId;
  final String? secondaryRegisterId;
  final bool clearSecondary;

  const MoveCategoryResult({
    required this.genreId,
    this.subcategoryId,
    this.registerId,
    this.secondaryGenreId,
    this.secondarySubcategoryId,
    this.secondaryRegisterId,
    this.clearSecondary = false,
  });
}

/// Outcome the headless notifier hands back to the widget for the metadata
/// mutations (move/classify/secondary/cleaning/edit). The notifier has no
/// BuildContext, so the widget maps each result to its own localized snackbar.
enum RecordingMutationResult {
  success,
  savedLocallyOnly,
  failed,
  forbidden,
  titleConflict,
}

/// What the server did with a metadata write, so the caller can tell a refusal
/// apart from not having reached the server at all (ENG-399).
enum _ServerWrite { accepted, rejected, forbidden, unreachable }

ClassifyResult? _missingFilled(
  LocalRecordingEntity own,
  LocalRecordingEntity ficha,
) {
  ClassifyResult fill({required bool genre}) {
    final genreId = genre && !recordingHasGenre(own.genreId)
        ? ficha.genreId
        : own.genreId;
    final kind = blankToNull(own.subcategoryId);
    return ClassifyResult(
      genreId: genreId,
      subcategoryId:
          genreId == ficha.genreId &&
              (kind == null || kind == kUnclassifiedSubcategoryId)
          ? ficha.subcategoryId
          : own.subcategoryId,
      registerId: blankToNull(own.registerId) ?? ficha.registerId,
      secondaryGenreId: own.secondaryGenreId,
      secondarySubcategoryId: own.secondarySubcategoryId,
      secondaryRegisterId: own.secondaryRegisterId,
    );
  }

  final filled = [fill(genre: true), fill(genre: false)]
      .where(
        (result) => !secondaryEqualsPrimary(
          primaryGenreId: result.genreId,
          primarySubcategoryId: result.subcategoryId,
          primaryRegisterId: result.registerId,
          secondaryGenreId: result.secondaryGenreId,
          secondarySubcategoryId: result.secondarySubcategoryId,
          secondaryRegisterId: result.secondaryRegisterId,
        ),
      )
      .firstOrNull;
  if (filled == null ||
      (filled.genreId == own.genreId &&
          filled.subcategoryId == own.subcategoryId &&
          filled.registerId == own.registerId)) {
    return null;
  }
  return filled;
}

const _kept = {
  RecordingMutationResult.success,
  RecordingMutationResult.savedLocallyOnly,
};

typedef _ServerWriteOutcome = ({
  _ServerWrite status,
  List<ReviewFlag>? reviewFlags,
});

final recordingDetailProvider = NotifierProvider.autoDispose
    .family<RecordingDetailNotifier, RecordingDetailState, String>(
      RecordingDetailNotifier.new,
    );

class RecordingDetailNotifier
    extends AutoDisposeFamilyNotifier<RecordingDetailState, String> {
  bool _disposed = false;

  @override
  RecordingDetailState build(String arg) {
    // Riverpod 2.6.1 has no ref.mounted; flag dispose so post-await writes bail
    // instead of mutating a disposed (autoDispose) notifier.
    ref.onDispose(() => _disposed = true);

    // Mirror the screen's real-time DB stream: patch an already-loaded recording
    // when the row changes (native only). It does not seed the initial load.
    if (!kIsWeb) {
      ref.listen<AsyncValue<LocalRecordingEntity?>>(
        localRecordingStreamProvider(arg),
        (_, next) {
          final updated = next.valueOrNull;
          if (updated == null) return;
          final current = state.recording;
          if (current == null || identical(current, updated)) return;
          state = state.copyWith(recording: updated);
        },
      );
    }

    return const RecordingDetailState();
  }

  LocalRecordingRepository get _localRepo =>
      ref.read(localRecordingRepositoryProvider);
  RecordingApiRepository get _apiRepo =>
      ref.read(recordingApiRepositoryProvider);
  AudioCacheDownloader get _cacheDownloader =>
      ref.read(audioCacheDownloaderProvider);
  RecordingFileImporter get _fileImporter =>
      ref.read(recordingFileImporterProvider);

  /// Resolves the recording (local → server-id fallback → metadata heal → API
  /// fallback), then resolves the storyteller and ensures the member cache is
  /// warm. Reproduces the screen's `_loadRecording` orchestration.
  Future<void> load() async {
    final held = state.recording != null;
    state = state.copyWith(isLoading: !held, isRefreshing: held);
    try {
      LocalRecording? recording;
      var deletedOnServer = false;
      var heldOnPhone = false;
      final isOnline = ref.read(syncNotifierProvider).isOnline;
      final viewer = ref.read(authNotifierProvider).currentUser?.id;

      if (kIsWeb) {
        (:recording, :deletedOnServer) = await _askServer();
        if (_disposed) return;
      } else {
        LocalRecording? seen(LocalRecording? row) =>
            row != null && shownTo(row, viewer) ? row : null;
        recording = seen(await _localRepo.getRecordingById(arg));
        if (_disposed) return;
        recording ??= seen(await _localRepo.getRecordingByServerId(arg));
        if (_disposed) return;
        heldOnPhone = recording != null;

        final current = recording;
        if (isOnline &&
            current != null &&
            _hasServerId(current) &&
            (_needsGcsRefresh(current) ||
                _needsUserRefresh(current) ||
                _needsSendTime(current))) {
          if (!_needsUserRefresh(current)) {
            state = state.copyWith(
              recording: entityShownTo(current, viewer),
              heldOnPhone: true,
              isLoading: false,
              isRefreshing: true,
            );
          }
          final healed = await _healMetadata(current);
          if (healed == null) return;
          recording = healed.recording;
          deletedOnServer = healed.deletedOnServer;
        }

        if (recording == null && !deletedOnServer) {
          try {
            (:recording, :deletedOnServer) = await _askServer();
            if (_disposed) return;
          } catch (_) {}
        }
      }

      final entity = _toShow(recording, deletedOnServer, viewer);
      state = state.copyWith(
        recording: entity,
        clearRecording: entity == null,
        heldOnPhone: heldOnPhone,
        isLoading: false,
        isRefreshing: false,
        isGone: entity == null && deletedOnServer,
      );

      if (isOnline && entity != null) {
        await ref
            .read(roleNotifierProvider.notifier)
            .fetchRoleForProject(entity.projectId);
        if (_disposed) return;
        // Bump so the widget re-reads role-derived permissions (mirrors the
        // screen's empty setState after the role fetch).
        state = state.copyWith();
      }
      if (entity != null) {
        await _resolveStoryteller(entity);
        await _ensureMembersLoaded(entity.projectId);
      }
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(isLoading: false, isRefreshing: false);
    }
  }

  LocalRecordingEntity? _toShow(
    LocalRecording? answer,
    bool deletedOnServer,
    String? viewer,
  ) {
    if (answer != null) return entityShownTo(answer, viewer);
    return deletedOnServer ? null : state.recording;
  }

  Future<({LocalRecording? recording, bool deletedOnServer})>
  _askServer() async {
    try {
      final server = await _apiRepo.getRecording(arg);
      return (
        recording: serverRecordingToLocal(server),
        deletedOnServer: false,
      );
    } catch (e) {
      if (!isRecordingNotFound(e)) rethrow;
      return (recording: null, deletedOnServer: true);
    }
  }

  /// Refreshes [current] from the server when its stored metadata is
  /// incomplete, and reads a 404 as "the server hard-deleted it".
  ///
  /// Returns null when the notifier was disposed mid-flight, which is [load]'s
  /// signal to abandon the rest of the load. Otherwise returns the row to carry
  /// on with — the reloaded one, [current] itself when the refresh failed for
  /// any other reason, or null once the row has been erased. Requires a
  /// non-empty `serverId` ([_hasServerId]).
  Future<({LocalRecording? recording, bool deletedOnServer})?> _healMetadata(
    LocalRecording current,
  ) async {
    try {
      final server = await _apiRepo.getRecording(current.serverId!);
      if (_disposed) return null;
      final updates = buildHealMetadataCompanion(
        local: current,
        server: server,
      );
      await _localRepo.updateRecordingIfUnchanged(current, updates);
      if (_disposed) return null;
      final reloaded = await _localRepo.getRecordingById(current.id);
      if (_disposed) return null;
      return (recording: reloaded, deletedOnServer: false);
    } catch (e) {
      final erasable =
          isRecordingNotFound(e) &&
          serverHasRecording(
            serverId: current.serverId,
            uploadStatus: current.uploadStatus,
          );
      if (!erasable) return (recording: current, deletedOnServer: false);
      final erased = await _eraseDeletedOnServer(current);
      if (_disposed) return null;
      if (erased) return (recording: null, deletedOnServer: true);
      final reloaded = await _localRepo.getRecordingById(current.id);
      if (_disposed) return null;
      return (recording: reloaded, deletedOnServer: false);
    }
  }

  /// The server hard-deleted this recording, so the local row and its audio are
  /// the leftovers of something that no longer exists anywhere — unless the row
  /// changed on this phone since it was read, which keeps both.
  Future<bool> _eraseDeletedOnServer(LocalRecording recording) async {
    final erased = await _localRepo.deleteRecordingIfSent(
      recording.id,
      recording.serverId!,
    );
    if (!erased) return false;
    if (recording.localFilePath.isEmpty) return true;
    try {
      await file_ops.deleteFile(recording.localFilePath);
    } on Exception catch (e, st) {
      // Best-effort: a missing/locked file must not abort the row delete.
      ref.read(errorReporterProvider).reportError(e, st);
    }
    return true;
  }

  bool _hasServerId(LocalRecording r) =>
      r.serverId != null && r.serverId!.isNotEmpty;

  bool _needsGcsRefresh(LocalRecording r) =>
      (r.gcsUrl == null || r.gcsUrl!.isEmpty) &&
      const {'uploaded', 'verified'}.contains(r.uploadStatus);

  bool _needsUserRefresh(LocalRecording r) =>
      r.userId == null || r.userId!.isEmpty;

  bool _needsSendTime(LocalRecording r) =>
      r.uploadedAt == null &&
      serverHasRecording(serverId: r.serverId, uploadStatus: r.uploadStatus);

  Future<void> _resolveStoryteller(LocalRecordingEntity recording) async {
    final id = recording.storytellerId;
    if (id == null || id.isEmpty) {
      if (!_disposed) state = state.copyWith(clearStoryteller: true);
      return;
    }
    final localRepo = ref.read(
      storyteller_providers.localStorytellerRepositoryProvider,
    );
    final cached = await localRepo.getById(id);
    if (_disposed) return;
    if (cached != null) state = state.copyWith(resolvedStoryteller: cached);
    if (!ref.read(syncNotifierProvider).isOnline) return;
    try {
      final apiRepo = ref.read(
        storyteller_providers.storytellerApiRepositoryProvider,
      );
      final remote = await apiRepo.get(id);
      if (_disposed) return;
      state = state.copyWith(resolvedStoryteller: remote);
    } catch (_) {
      if (!_disposed && cached == null) {
        state = state.copyWith(clearStoryteller: true);
      }
    }
  }

  Future<void> _ensureMembersLoaded(String projectId) async {
    if (ref.read(memberNotifierProvider).members.isEmpty &&
        ref.read(syncNotifierProvider).isOnline) {
      await ref.read(memberNotifierProvider.notifier).fetchMembers(projectId);
      if (!_disposed) state = state.copyWith();
    }
  }

  /// Stores what the server said the recording still owes after a write it
  /// accepted (ENG-379).
  ///
  /// The pendency rule reads these off the local row for any recording the
  /// server knows about, and `load()` re-reads that row on native — so this has
  /// to land before the reload or the screen shows the state from before the
  /// edit. A null [flags] means the response said nothing about them and the
  /// stored answer stands.
  ///
  /// Best-effort by design: the edit itself already succeeded on the server, and
  /// failing to cache its flags must not undo that or be reported to the user as
  /// a failed save. Reported rather than swallowed (ENG-102).
  Future<void> _storeReviewFlags(String id, List<ReviewFlag>? flags) async {
    if (kIsWeb || flags == null || _disposed) return;
    try {
      await _localRepo.updateReviewFlags(id, flags);
    } catch (e, st) {
      if (_disposed) return;
      ref.read(errorReporterProvider).reportError(e, st);
    }
  }

  /// Assigns or removes the storyteller (ENG-411).
  ///
  /// The sixth metadata mutation to join the outbox. It used to swallow every
  /// exception, which made a refused write and an unreachable server the same
  /// thing: offline the change landed on the local row with nothing owed, so it
  /// never went up; on a 403 the row was written anyway and stood there
  /// asserting a storyteller the server had rejected.
  Future<RecordingMutationResult> setStoryteller(
    LocalRecordingEntity recording,
    Storyteller? storyteller,
  ) => _tellStoryteller(recording, storyteller?.id);

  Future<RecordingMutationResult?> takeFichaOf(
    LocalRecordingEntity ficha,
  ) async {
    final own = await _localRepo.getRecordingEntityById(arg);
    if (own == null || _disposed) return null;
    final filled = _missingFilled(own, ficha);
    final classified = filled == null
        ? RecordingMutationResult.success
        : await classify(own, filled);
    final storytellerId = ficha.storytellerId;
    if (storytellerId == null ||
        blankToNull(own.storytellerId) != null ||
        _disposed ||
        !_kept.contains(classified)) {
      return classified;
    }
    final told = await _tellStoryteller(state.recording ?? own, storytellerId);
    return told == RecordingMutationResult.success ? classified : told;
  }

  Future<RecordingMutationResult> _tellStoryteller(
    LocalRecordingEntity recording,
    String? storytellerId,
  ) => _whileAlive(
    () => _oneSender(
      recording.id,
      () => _writeStoryteller(recording, storytellerId),
    ),
  );

  Future<RecordingMutationResult> _writeStoryteller(
    LocalRecordingEntity recording,
    String? storytellerId,
  ) async {
    // The same gate as the other mutations: a recording the server has never
    // seen owes it nothing — the storyteller rides along on the upload's create
    // call, and the drain skips a row without a `serverId`.
    final hasServerId =
        recording.serverId != null && recording.serverId!.isNotEmpty;

    var sendable = await _sendableId(storytellerId);
    if (storytellerId != null &&
        sendable == null &&
        hasServerId &&
        await _isServerOnly(recording.id)) {
      sendable = await _sendStorytellerNow(storytellerId);
      if (sendable == null || _disposed) return RecordingMutationResult.failed;
    }
    final unsent = storytellerId != null && sendable == null;
    final waitsForStoryteller = unsent && hasServerId;
    final heldBack = waitsForStoryteller && !await _canSendNow();

    List<ReviewFlag>? serverFlags;
    var localOnly = false;
    if ((kIsWeb || hasServerId) && !unsent) {
      final write = await _pushMetadata(
        recording.serverId ?? recording.id,
        // An empty id asks for "no storyteller"; a null would be omitted and
        // leave the server's copy standing.
        UpdateRecordingRequest(storytellerId: sendable ?? ''),
      );
      final refusal = _refusal(write.status);
      if (refusal != null) return refusal;
      if (_disposed) return RecordingMutationResult.success;
      serverFlags = write.reviewFlags;
      localOnly = write.status == _ServerWrite.unreachable;
      if (localOnly && await _isServerOnly(recording.id)) {
        return RecordingMutationResult.failed;
      }
    }
    final saved = localOnly || heldBack
        ? RecordingMutationResult.savedLocallyOnly
        : RecordingMutationResult.success;

    if (!kIsWeb) {
      await _keepStoryteller(
        recording.id,
        sendable ?? storytellerId,
        serverFlags: serverFlags,
        owed: hasServerId ? localOnly || waitsForStoryteller : null,
      );
      if (_disposed) return saved;
    }
    if (waitsForStoryteller && !heldBack) {
      unawaited(ref.read(syncNotifierProvider.notifier).processQueue());
    }
    await load();
    return saved;
  }

  Future<String?> _sendableId(String? storytellerId) async =>
      storytellerId == null
      ? null
      : await ref
            .read(storyteller_providers.localStorytellerRepositoryProvider)
            .sendableId(storytellerId);

  Future<String?> _sendStorytellerNow(String storytellerId) async =>
      await _canSendNow()
      ? await ref
            .read(sync_providers.syncEngineProvider)
            .sendStoryteller(storytellerId)
      : null;

  /// [owed] is null for a recording the server has never seen: it owes nothing.
  Future<void> _keepStoryteller(
    String recordingId,
    String? storytellerId, {
    required List<ReviewFlag>? serverFlags,
    required bool? owed,
  }) async {
    await _localRepo.setStoryteller(recordingId, storytellerId: storytellerId);
    if (_disposed) return;
    await _storeReviewFlags(recordingId, serverFlags);
    if (_disposed || owed == null) return;
    await _settleOutbox(recordingId, const {
      PendingMetadataField.storyteller,
    }, owed: owed);
  }

  Future<RecordingMutationResult> saveDetails(
    LocalRecordingEntity recording, {
    required String title,
    required String description,
    Storyteller? storyteller,
    Set<PendingMetadataField>? tried,
  }) => _whileAlive(
    () => _saveDetails(
      recording,
      title: title,
      description: description,
      storyteller: storyteller,
      tried: tried,
    ),
  );

  Future<RecordingMutationResult> _saveDetails(
    LocalRecordingEntity recording, {
    required String title,
    required String description,
    Storyteller? storyteller,
    Set<PendingMetadataField>? tried,
  }) async {
    final isOnline = ref.read(syncNotifierProvider).isOnline;
    final localRepo = kIsWeb ? null : _localRepo;
    final serverOnly = await _isServerOnly(recording.id);

    final titleChanged = _changed(
      PendingMetadataField.title,
      title,
      recording.title,
      tried,
    );
    final descriptionChanged = _changed(
      PendingMetadataField.description,
      description,
      recording.description,
      tried,
    );

    final outcomes = [RecordingMutationResult.success];
    RecordingMutationResult saved() => outcomes.reduce(_worse);

    if (titleChanged) {
      try {
        final titleResult = await _oneSender(
          recording.id,
          () => _sendTitle(recording, title, isOnline, serverOnly),
        );
        outcomes.add(switch (titleResult) {
          SaveTitleResult.savedLocallyOnly =>
            RecordingMutationResult.savedLocallyOnly,
          SaveTitleResult.rejected => RecordingMutationResult.failed,
          _ => RecordingMutationResult.success,
        });
        if (serverOnly && titleResult == SaveTitleResult.savedLocallyOnly) {
          return RecordingMutationResult.failed;
        }
        if (_disposed) return saved();
        if (titleResult != SaveTitleResult.noChange &&
            titleResult != SaveTitleResult.emptyRejected) {
          _showTitle(title);
        }
      } on ForbiddenException {
        return RecordingMutationResult.forbidden;
      } on ConflictException {
        // The new title is taken too. Nothing was written locally, so the row
        // keeps its old title and its failed_conflict status — the banner stays
        // and the user can pick another name.
        return RecordingMutationResult.titleConflict;
      }
    }

    if (storyteller != null &&
        _changed(
          PendingMetadataField.storyteller,
          storyteller.id,
          recording.storytellerId,
          tried,
        )) {
      final result = await _oneSender(
        recording.id,
        () => _writeStoryteller(recording, storyteller.id),
      );
      outcomes.add(result);
      if (_disposed ||
          result.index >= RecordingMutationResult.forbidden.index ||
          serverOnly && result == RecordingMutationResult.failed) {
        return saved();
      }
    }

    if (descriptionChanged) {
      try {
        final descriptionResult = await _oneSender(recording.id, () async {
          final result = await saveRecordingDescription(
            recordingId: recording.id,
            serverId: recording.serverId,
            description: description,
            isWeb: kIsWeb,
            isOnline: ref.read(syncNotifierProvider).isOnline,
            apiRepo: _apiRepo,
            localRepo: localRepo,
          );
          final localOnly = result == SaveDescriptionResult.savedLocallyOnly;
          if (!(serverOnly && localOnly)) {
            await _settleOutbox(recording.id, const {
              PendingMetadataField.description,
            }, owed: localOnly);
          }
          return result;
        });
        final descriptionLocalOnly =
            descriptionResult == SaveDescriptionResult.savedLocallyOnly;
        outcomes.add(switch (descriptionResult) {
          SaveDescriptionResult.savedLocallyOnly =>
            RecordingMutationResult.savedLocallyOnly,
          SaveDescriptionResult.rejected => RecordingMutationResult.failed,
          SaveDescriptionResult.saved => RecordingMutationResult.success,
        });
        if (serverOnly && descriptionLocalOnly) {
          return RecordingMutationResult.failed;
        }
        if (_disposed) return saved();
      } on ForbiddenException {
        return RecordingMutationResult.forbidden;
      }
    }

    outcomes.add(
      await _requeueUnparked(recording, titleChanged, descriptionChanged),
    );
    if (_disposed) return saved();

    final owed = await _oneSender(
      recording.id,
      () => _sendOwedDetails(recording.id),
    );
    if (_disposed) return saved();
    if (titleChanged || descriptionChanged || owed != null) {
      await load();
    }
    if (owed != null) outcomes.add(owed);
    return saved();
  }

  Future<SaveTitleResult> _sendTitle(
    LocalRecordingEntity recording,
    String title,
    bool isOnline,
    bool serverOnly,
  ) async {
    final result = await saveRecordingTitle(
      recordingId: recording.id,
      currentTitle: null,
      serverId: recording.serverId,
      newTitle: title,
      isWeb: kIsWeb,
      isOnline: isOnline,
      apiRepo: _apiRepo,
      localRepo: kIsWeb ? null : _localRepo,
    );
    if (result != SaveTitleResult.noChange &&
        result != SaveTitleResult.emptyRejected &&
        !(serverOnly && result == SaveTitleResult.savedLocallyOnly)) {
      // The use-case reports `saved` both for a write the server took and for
      // one that never needed it (no server copy). Settling either way is
      // right: the second is a no-op on a row that owes nothing, and it is
      // what clears a title owed from an earlier offline rename.
      await _settleOutbox(recording.id, const {
        PendingMetadataField.title,
      }, owed: result == SaveTitleResult.savedLocallyOnly);
    }
    return result;
  }

  bool _changed(
    PendingMetadataField field,
    String typed,
    String? opened,
    Set<PendingMetadataField>? tried,
  ) {
    final changed =
        (tried?.contains(field) ?? false) || typed != (opened ?? '').trim();
    if (changed) tried?.add(field);
    return changed;
  }

  Future<bool> _canSendNow() async {
    final sync = ref.read(syncNotifierProvider);
    return sync.isOnline &&
        (!sync.autoUploadWifiOnly ||
            await ref
                .read(sync_providers.connectivityServiceProvider)
                .isOnWifi);
  }

  Future<bool> _isServerOnly(String id) async =>
      !kIsWeb && await _localRepo.getRecordingById(id) == null;

  void _showTitle(String title) {
    ref
        .read(recordingsListNotifierProvider.notifier)
        .patchRecordingTitle(arg, title);
    state = state.copyWith(recording: state.recording?.copyWith(title: title));
  }

  Future<RecordingMutationResult> _requeueUnparked(
    LocalRecordingEntity recording,
    bool titleChanged,
    bool descriptionChanged,
  ) async {
    final unparked = switch (recording.uploadStatus) {
      'failed_conflict' => titleChanged,
      'failed_description' => descriptionChanged,
      _ => false,
    };
    if (!unparked) return RecordingMutationResult.success;
    await ref.read(syncNotifierProvider.notifier).resetAndRetry(recording.id);
    if (_disposed || kIsWeb) return RecordingMutationResult.success;
    final row = await _localRepo.getRecordingById(recording.id);
    return row?.uploadStatus == 'failed_conflict'
        ? RecordingMutationResult.titleConflict
        : RecordingMutationResult.success;
  }

  static RecordingMutationResult _worse(
    RecordingMutationResult a,
    RecordingMutationResult b,
  ) => a.index >= b.index ? a : b;

  Future<RecordingMutationResult?> _sendOwedDetails(String id) async {
    if (kIsWeb) return null;
    final before = await _localRepo.getRecordingById(id);
    final serverId = before?.serverId;
    if (before == null || serverId == null) return null;
    final owed = decodePendingMetadataFields(before.pendingMetadataJson);
    if (owed.isEmpty) return null;
    await _settleOutbox(id, owed, owed: true);
    if (!ref.read(syncNotifierProvider).isOnline) {
      return RecordingMutationResult.savedLocallyOnly;
    }
    final row = (await _localRepo.getRecordingById(id))!;
    final (row: sendRow, :fields) = await readyToSend(
      row,
      owed,
      ref.read(storyteller_providers.localStorytellerRepositoryProvider),
    );
    if (fields.isEmpty) return null;
    try {
      final outcome = await _apiRepo.updateRecording(
        serverId,
        buildPendingMetadataRequest(sendRow, fields),
      );
      if (_disposed) return null;
      if (!outcome.success) {
        await _parkOwed(id, MetadataSyncStatus.failedExhausted);
        return RecordingMutationResult.failed;
      }
      await _localRepo.clearPushedMetadataFields(
        id,
        fields.difference({PendingMetadataField.audio}),
        row,
      );
      await _storeReviewFlags(id, outcome.reviewFlags);
    } on ForbiddenException {
      await _parkOwed(id, MetadataSyncStatus.failedForbidden);
      return RecordingMutationResult.forbidden;
    } on ConflictException {
      await _parkOwed(id, MetadataSyncStatus.failedConflict);
      return RecordingMutationResult.titleConflict;
    } on UnauthorizedException {
      return RecordingMutationResult.savedLocallyOnly;
    } on AppException catch (e) {
      if (e.retryable) return RecordingMutationResult.savedLocallyOnly;
      await _parkOwed(id, MetadataSyncStatus.failedExhausted);
      return RecordingMutationResult.failed;
    } on Exception {
      return RecordingMutationResult.savedLocallyOnly;
    }
    return RecordingMutationResult.success;
  }

  Future<void> _parkOwed(String id, String status) =>
      _localRepo.markMetadataSyncTerminal(id, status: status);

  /// Sends a metadata write to the server, classifying the outcome instead of
  /// collapsing every failure into one (ENG-399).
  ///
  /// A refusal (403, or a response that says it did not take) is a real error
  /// and the caller must not write locally. Not reaching the server — offline,
  /// or a request that never came back — is not: the caller mirrors the edit to
  /// the local row and tells the user it stopped there. Web has no local row,
  /// so there is nothing to fall back to and an unreachable server is simply a
  /// failure.
  Future<_ServerWriteOutcome> _pushMetadata(
    String serverId,
    UpdateRecordingRequest request,
  ) async {
    if (!kIsWeb && !ref.read(syncNotifierProvider).isOnline) {
      return (status: _ServerWrite.unreachable, reviewFlags: null);
    }
    try {
      final outcome = await _apiRepo.updateRecording(serverId, request);
      return (
        status: outcome.success ? _ServerWrite.accepted : _ServerWrite.rejected,
        reviewFlags: outcome.reviewFlags,
      );
    } on ForbiddenException {
      return (status: _ServerWrite.forbidden, reviewFlags: null);
    } catch (_) {
      return (
        status: kIsWeb ? _ServerWrite.rejected : _ServerWrite.unreachable,
        reviewFlags: null,
      );
    }
  }

  /// Records that the server is still owed [fields], or drops them once it has
  /// taken them (ENG-403).
  ///
  /// Only the *names* are stored. The local row already holds the edited value
  /// — every caller below writes it there first — so the drain reads the value
  /// back off the row when it finally reaches the server. That is what makes
  /// two offline edits to one field collapse into a single write instead of a
  /// replay, and what keeps a field this device never touched out of the PATCH.
  ///
  /// Callers must only reach here when the recording actually has a server copy
  /// to owe; without one the metadata rides along on the upload's create call
  /// and a pendency would never be drainable.
  Future<void> _settleOutbox(
    String id,
    Set<PendingMetadataField> fields, {
    required bool owed,
  }) async {
    if (kIsWeb || _disposed) return;
    if (owed) {
      await _localRepo.markMetadataPending(
        id,
        fields,
        editedBy: ref.read(authNotifierProvider).currentUser?.id,
      );
    } else {
      await _localRepo.clearPendingMetadataFields(id, fields);
    }
  }

  /// Maps a server refusal to the result the widget reports, or null when the
  /// caller should carry on and write the local row.
  RecordingMutationResult? _refusal(_ServerWrite status) => switch (status) {
    _ServerWrite.forbidden => RecordingMutationResult.forbidden,
    _ServerWrite.rejected => RecordingMutationResult.failed,
    _ServerWrite.accepted || _ServerWrite.unreachable => null,
  };

  Future<RecordingMutationResult>? _toggling;

  Future<RecordingMutationResult> toggleCleaningStatus(
    LocalRecordingEntity recording,
  ) => _toggling ??= _writeCleaningStatus(
    recording,
    const {'none', 'cleaned'}.contains(recording.cleaningStatus)
        ? 'needs_cleaning'
        : 'none',
  ).whenComplete(() => _toggling = null);

  Future<RecordingMutationResult> undoCleaningMark() async {
    final recording = state.recording;
    if (recording == null) return RecordingMutationResult.failed;
    return _writeCleaningStatus(recording, 'none');
  }

  Future<RecordingMutationResult> _writeCleaningStatus(
    LocalRecordingEntity recording,
    String newStatus,
  ) => _whileAlive(
    () => _oneSender(
      recording.id,
      () => _saveCleaningStatus(recording, newStatus),
    ),
  );

  Future<RecordingMutationResult> _saveCleaningStatus(
    LocalRecordingEntity recording,
    String newStatus,
  ) async {
    // `serverId`, not `uploadStatus` — the same gate the other four mutations
    // use. The two agreed only because `markAsUploaded` writes the status and
    // the id in one statement, an undocumented invariant the outbox would have
    // made load-bearing: were it ever to break, this would mark a pendency that
    // `getPendingMetadataSyncsOf` (which requires a `serverId`) never selects,
    // and the row would read as pending forever. It also closes a gap of its
    // own — a row that has a `serverId` but is not yet `uploaded` skips the
    // create on retry, so a cleaning status written only locally would never
    // reach the server at all.
    final hasServerId =
        recording.serverId != null && recording.serverId!.isNotEmpty;
    if (hasServerId && await _owesCleaning()) {
      return _queueCleaningStatus(newStatus);
    }

    var localOnly = false;
    if (kIsWeb || hasServerId) {
      final write = await _pushMetadata(
        recording.serverId ?? recording.id,
        UpdateRecordingRequest(cleaningStatus: newStatus),
      );
      final refusal = _refusal(write.status);
      if (refusal != null) return refusal;
      if (_disposed) return RecordingMutationResult.success;
      localOnly = write.status == _ServerWrite.unreachable;
    }
    final saved = localOnly
        ? RecordingMutationResult.savedLocallyOnly
        : RecordingMutationResult.success;

    if (!kIsWeb) {
      await _localRepo.updateCleaningStatus(arg, newStatus);
      if (_disposed) return saved;
      if (hasServerId) {
        await _settleOutbox(arg, const {
          PendingMetadataField.cleaningStatus,
        }, owed: localOnly);
        if (_disposed) return saved;
      }
    }
    await load();
    return saved;
  }

  Future<bool> _owesCleaning() async {
    if (kIsWeb) return false;
    final row = await _localRepo.getRecordingById(arg);
    return row != null &&
        decodePendingMetadataFields(
          row.pendingMetadataJson,
        ).contains(PendingMetadataField.cleaningStatus);
  }

  Future<RecordingMutationResult> _queueCleaningStatus(String status) async {
    await _localRepo.updateCleaningStatus(arg, status);
    await _settleOutbox(arg, const {
      PendingMetadataField.cleaningStatus,
    }, owed: true);
    if (_disposed) return RecordingMutationResult.savedLocallyOnly;
    final online = ref.read(syncNotifierProvider).isOnline;
    if (online) {
      unawaited(ref.read(syncNotifierProvider.notifier).processQueue());
    }
    await load();
    return online
        ? RecordingMutationResult.success
        : RecordingMutationResult.savedLocallyOnly;
  }

  Future<RecordingMutationResult> moveCategory(
    LocalRecordingEntity recording,
    MoveCategoryResult result,
  ) => _whileAlive(
    () => _oneSender(recording.id, () => _moveCategory(recording, result)),
  );

  Future<RecordingMutationResult> _moveCategory(
    LocalRecordingEntity recording,
    MoveCategoryResult result,
  ) async {
    final secondaryChanged = result.clearSecondary
        ? _hasSecondary(recording)
        : _secondaryOf(recording) !=
              (
                result.secondaryGenreId,
                result.secondarySubcategoryId,
                result.secondaryRegisterId,
              );
    final changed = secondaryChanged ? result : null;
    final write = await _pushMetadata(
      recording.serverId ?? recording.id,
      UpdateRecordingRequest(
        genreId: result.genreId,
        subcategoryId: result.subcategoryId ?? kUnclassifiedSubcategoryId,
        registerId: result.registerId,
        secondaryGenreId: changed?.secondaryGenreId,
        secondarySubcategoryId: changed?.secondarySubcategoryId,
        secondaryRegisterId: changed?.secondaryRegisterId,
        clearSecondary: result.clearSecondary,
      ),
    );
    final refusal = _refusal(write.status);
    if (refusal != null) return refusal;
    if (_disposed) return RecordingMutationResult.success;

    final serverFlags = write.reviewFlags;
    final localOnly = write.status == _ServerWrite.unreachable;
    if (localOnly && await _isServerOnly(recording.id)) {
      return RecordingMutationResult.failed;
    }
    final saved = localOnly
        ? RecordingMutationResult.savedLocallyOnly
        : RecordingMutationResult.success;

    if (!kIsWeb) {
      await _localRepo.moveCategory(
        recording.id,
        genreId: result.genreId,
        subcategoryId: result.subcategoryId,
        registerId: result.registerId,
        clearSecondary: result.clearSecondary,
        secondary: secondaryChanged
            ? (
                genreId: result.secondaryGenreId,
                subcategoryId: result.secondarySubcategoryId,
                registerId: result.secondaryRegisterId,
              )
            : null,
      );
      if (_disposed) return saved;
      await _storeReviewFlags(recording.id, serverFlags);
      if (_disposed) return saved;
      // Unlike the other mutations this one pushes without checking for a
      // server copy, so the "unreachable" it reports for a recording the server
      // never had is not something the drain could ever settle.
      if (recording.serverId != null && recording.serverId!.isNotEmpty) {
        await _settleOutbox(recording.id, {
          PendingMetadataField.genre,
          PendingMetadataField.subcategory,
          if (result.registerId != null) PendingMetadataField.register,
          if (secondaryChanged) PendingMetadataField.secondary,
        }, owed: localOnly);
        if (_disposed) return saved;
      }
    }

    if (ref.read(syncNotifierProvider).isOnline) {
      unawaited(
        ref
            .read(statsNotifierProvider.notifier)
            .fetchGenreStats(recording.projectId),
      );
    }
    await load();
    return saved;
  }

  Future<RecordingMutationResult> saveClassification(
    ClassifyResult answer, {
    required bool reclassify,
  }) => switch (state.recording) {
    final now?
        when reclassify &&
            !now.isUnclassified &&
            (now.serverId ?? '').isNotEmpty =>
      moveCategory(
        now,
        MoveCategoryResult(
          genreId: answer.genreId,
          subcategoryId: answer.subcategoryId,
          registerId: answer.registerId == now.registerId
              ? null
              : answer.registerId,
          secondaryGenreId: now.secondaryGenreId,
          secondarySubcategoryId: now.secondarySubcategoryId,
          secondaryRegisterId: now.secondaryRegisterId,
        ),
      ),
    final now? => classify(now, answer),
    null => Future.value(RecordingMutationResult.failed),
  };

  Future<RecordingMutationResult> classify(
    LocalRecordingEntity recording,
    ClassifyResult result,
  ) => _whileAlive(
    () => _oneSender(recording.id, () => _classify(recording, result)),
  );

  Future<RecordingMutationResult> _classify(
    LocalRecordingEntity recording,
    ClassifyResult result,
  ) async {
    final hasServerId =
        recording.serverId != null && recording.serverId!.isNotEmpty;

    final clearSecondary =
        result.secondaryGenreId == null &&
        result.secondaryRegisterId == null &&
        (recording.secondaryGenreId != null ||
            recording.secondaryRegisterId != null);
    final secondaryChanged =
        _secondaryOf(recording) !=
        (
          result.secondaryGenreId,
          result.secondarySubcategoryId,
          result.secondaryRegisterId,
        );
    final changed = secondaryChanged ? result : null;

    // The gate stays `hasServerId`, not uploadStatus: a recording the server
    // has never seen owes it nothing, so skipping the call is not a fallback
    // and must not be reported as a pending edit.
    List<ReviewFlag>? serverFlags;
    var localOnly = false;
    if (hasServerId) {
      final write = await _pushMetadata(
        recording.serverId!,
        UpdateRecordingRequest(
          genreId: result.genreId,
          subcategoryId: result.subcategoryId ?? kUnclassifiedSubcategoryId,
          registerId: result.registerId,
          secondaryGenreId: changed?.secondaryGenreId,
          secondarySubcategoryId: changed?.secondarySubcategoryId,
          secondaryRegisterId: changed?.secondaryRegisterId,
          clearSecondary: clearSecondary,
        ),
      );
      final refusal = _refusal(write.status);
      if (refusal != null) return refusal;
      if (_disposed) return RecordingMutationResult.success;
      serverFlags = write.reviewFlags;
      localOnly = write.status == _ServerWrite.unreachable;
      if (localOnly && await _isServerOnly(recording.id)) {
        return RecordingMutationResult.failed;
      }
    }
    final saved = localOnly
        ? RecordingMutationResult.savedLocallyOnly
        : RecordingMutationResult.success;

    if (!kIsWeb) {
      await _localRepo.classify(
        recording.id,
        genreId: result.genreId,
        subcategoryId: result.subcategoryId,
        registerId: result.registerId,
        secondaryGenreId: result.secondaryGenreId,
        secondarySubcategoryId: result.secondarySubcategoryId,
        secondaryRegisterId: result.secondaryRegisterId,
        leaveSecondary: !secondaryChanged,
      );
      if (_disposed) return saved;
      await _storeReviewFlags(recording.id, serverFlags);
      if (_disposed) return saved;
      final classification = {
        PendingMetadataField.genre,
        PendingMetadataField.subcategory,
        PendingMetadataField.register,
        if (secondaryChanged) PendingMetadataField.secondary,
      };
      if (hasServerId) {
        await _settleOutbox(recording.id, classification, owed: localOnly);
        if (_disposed) return saved;
      } else {
        final now = await _localRepo.getRecordingById(recording.id);
        if (_disposed) return saved;
        if (now != null && _hasServerId(now)) {
          await _settleOutbox(recording.id, classification, owed: true);
          if (_disposed) return saved;
        }
      }

      if (!hasServerId && ref.read(syncNotifierProvider).isOnline) {
        unawaited(ref.read(syncNotifierProvider.notifier).processQueue());
      }
    }

    if (ref.read(syncNotifierProvider).isOnline) {
      unawaited(
        ref
            .read(statsNotifierProvider.notifier)
            .fetchGenreStats(recording.projectId),
      );
    }
    await load();
    return saved;
  }

  Future<T> _whileAlive<T>(Future<T> Function() write) {
    final alive = ref.keepAlive();
    return write().whenComplete(alive.close);
  }

  Future<T> _oneSender<T>(String id, Future<T> Function() send) =>
      kIsWeb ? send() : _localRepo.sendingMetadataOf(id, send);

  static (String?, String?, String?) _secondaryOf(
    LocalRecordingEntity recording,
  ) => (
    recording.secondaryGenreId,
    recording.secondarySubcategoryId,
    recording.secondaryRegisterId,
  );

  static bool _hasSecondary(LocalRecordingEntity recording) =>
      _secondaryOf(recording) != (null, null, null);

  /// Persists (or clears, when [values] is null) the secondary classification.
  Future<void> _secondaryWrites = Future.value();

  Future<RecordingMutationResult> saveSecondary(
    LocalRecordingEntity recording,
    SecondaryValues? values,
  ) => _whileAlive(() {
    final write = _secondaryWrites.then(
      (_) => _oneSender(recording.id, () => _writeSecondary(recording, values)),
    );
    _secondaryWrites = write.then<void>((_) {}, onError: (_) {});
    return write;
  });

  Future<RecordingMutationResult> _writeSecondary(
    LocalRecordingEntity recording,
    SecondaryValues? values,
  ) async {
    final hasServerId =
        recording.serverId != null && recording.serverId!.isNotEmpty;
    final clearSecondary = values == null;

    List<ReviewFlag>? serverFlags;
    var localOnly = false;
    if (hasServerId) {
      final write = await _pushMetadata(
        recording.serverId!,
        UpdateRecordingRequest(
          secondaryGenreId: values?.genreId,
          secondarySubcategoryId: values?.subcategoryId,
          secondaryRegisterId: values?.registerId,
          clearSecondary: clearSecondary,
        ),
      );
      final refusal = _refusal(write.status);
      if (refusal != null) return refusal;
      if (_disposed) return RecordingMutationResult.success;
      serverFlags = write.reviewFlags;
      localOnly = write.status == _ServerWrite.unreachable;
    }
    final saved = localOnly
        ? RecordingMutationResult.savedLocallyOnly
        : RecordingMutationResult.success;

    if (!kIsWeb) {
      await _localRepo.updateSecondaryClassification(
        recording.id,
        genreId: values?.genreId,
        subcategoryId: values?.subcategoryId,
        registerId: values?.registerId,
      );
      if (_disposed) return saved;
      await _storeReviewFlags(recording.id, serverFlags);
      if (_disposed) return saved;
      if (hasServerId) {
        await _settleOutbox(recording.id, const {
          PendingMetadataField.secondary,
        }, owed: localOnly);
        if (_disposed) return saved;
      }
    }

    await load();
    return saved;
  }

  /// Downloads the recording's audio from GCS and caches it locally, then
  /// reloads. Throws on download failure so the widget can surface the error
  /// (and dismiss its progress dialog) exactly as the screen did inline.
  Future<void> downloadAndCache(LocalRecordingEntity recording) async {
    final path = await _cacheDownloader(
      url: recording.gcsUrl!,
      format: recording.format,
    );
    if (_disposed) return;
    await _localRepo.cacheDownloadedAudio(
      recording: recording,
      localFilePath: path,
    );
    if (_disposed) return;
    await load();
  }

  Future<void> downloadInBrowser(LocalRecordingEntity recording) async {
    final save = ref.read(browserSaveProvider);
    final storage = ref.read(httpClientProvider);
    final signed = await _apiRepo.downloadUrl(recording.serverId!);
    save(await fetchSignedAudio(storage, signed.url), signed.filename);
  }

  Future<bool> replaceCannotBeUndone(String recordingId) async {
    final row = await _localRepo.getRecordingById(recordingId);
    return row != null &&
        serverHasRecording(
          serverId: row.serverId,
          uploadStatus: row.uploadStatus,
        ) &&
        await resolveRecordingPath(row.localFilePath) == null;
  }

  Future<ReplaceAudioOutcome> replaceAudio(
    LocalRecordingEntity recording, {
    required String sourcePath,
    required String fileName,
    required Future<double> Function() durationOf,
    required Future<bool> Function() confirmForGood,
  }) async {
    var confirmed = false;
    Future<bool> askedAndRefused() async {
      if (confirmed || !await replaceCannotBeUndone(recording.id)) return false;
      confirmed = await confirmForGood();
      return !confirmed;
    }

    if (await askedAndRefused()) {
      return const AudioRefused(AudioRefusal.declined);
    }
    final picked = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    if (picked != recording.format.toLowerCase()) {
      return const AudioRefused(AudioRefusal.otherFormat);
    }
    final seconds = await durationOf();
    if (seconds <= 0) return const AudioRefused(AudioRefusal.unreadable);
    return _inAudioTurn(
      () => _importAndSwap(
        recording,
        sourcePath: sourcePath,
        fileName: fileName,
        seconds: seconds,
        askedAndRefused: askedAndRefused,
      ),
    );
  }

  Future<ReplaceAudioOutcome> _importAndSwap(
    LocalRecordingEntity recording, {
    required String sourcePath,
    required String fileName,
    required double seconds,
    required Future<bool> Function() askedAndRefused,
  }) async {
    final row = await _localRepo.getRecordingById(recording.id);
    if (row == null) return const AudioRefused(AudioRefusal.failed);
    final oldPath =
        await resolveRecordingPath(row.localFilePath) ?? row.localFilePath;
    try {
      final imported = await _fileImporter(
        sourcePath: sourcePath,
        fileName: fileName,
        oldPath: oldPath,
        recordingId: recording.id,
        format: recording.format,
      );
      final replaced = AudioReplaced(
        recordingId: recording.id,
        oldPath: oldPath,
        oldDurationSeconds: row.durationSeconds,
        oldSizeBytes: row.fileSizeBytes,
        newPath: imported.path,
        trashedPath: imported.trashedPath,
      );
      if (imported.trashedPath == null && await askedAndRefused()) {
        await file_ops.deleteFile(imported.path);
        return const AudioRefused(AudioRefusal.declined);
      }
      if (_disposed) return replaced;
      if (!await _swapAudioAndResend(
        recording.id,
        imported.path,
        seconds,
        imported.sizeBytes,
      )) {
        await file_ops.deleteFile(imported.path);
        return const AudioRefused(AudioRefusal.failed);
      }
      if (_disposed) return replaced;
      await load();
      return replaced;
    } on FileSystemException {
      return const AudioRefused(AudioRefusal.failed);
    }
  }

  Future<void> _audioTurn = Future.value();

  Future<T> _inAudioTurn<T>(Future<T> Function() step) {
    final run = _audioTurn.then((_) => step());
    _audioTurn = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<bool> undoReplaceAudio(AudioReplaced replaced) =>
      _inAudioTurn(() => _undoReplaceAudio(replaced));

  Future<bool> _undoReplaceAudio(AudioReplaced replaced) async {
    final trashed = replaced.trashedPath;
    if (trashed == null) return false;
    final row = await _localRepo.getRecordingById(replaced.recordingId);
    if (row?.localFilePath != replaced.newPath) return false;
    if (!await RecordingTrash.giveBackFile(trashed, to: replaced.oldPath)) {
      return false;
    }
    if (_disposed) return true;
    if (!await _swapAudioAndResend(
      replaced.recordingId,
      replaced.oldPath,
      replaced.oldDurationSeconds,
      replaced.oldSizeBytes,
    )) {
      await RecordingTrash.putInTrash(
        sourcePath: replaced.oldPath,
        metadata: {'recordingId': replaced.recordingId, 'reason': 'replaced'},
      );
      return false;
    }
    await RecordingTrash.putInTrash(
      sourcePath: replaced.newPath,
      metadata: {'recordingId': replaced.recordingId, 'reason': 'undone'},
    ).catchError((_) => null, test: (e) => e is FileSystemException);
    WaveformExtractor.invalidate(replaced.newPath);
    if (_disposed) return true;
    await load();
    return true;
  }

  Future<bool> _swapAudioAndResend(
    String recordingId,
    String path,
    double seconds,
    int sizeBytes,
  ) async {
    final swapped = await _localRepo.replaceAudioAndQueueResend(
      recordingId: recordingId,
      newFilePath: path,
      newDurationSeconds: seconds,
      newFileSizeBytes: sizeBytes,
      editedBy: ref.read(authNotifierProvider).currentUser?.id,
    );
    if (swapped && !_disposed) {
      unawaited(ref.read(syncNotifierProvider.notifier).processQueue());
    }
    return swapped;
  }
}
