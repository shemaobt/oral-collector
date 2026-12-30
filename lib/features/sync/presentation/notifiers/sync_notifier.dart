import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' show Locale, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/platform/disk_space.dart' as disk_space;
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../l10n/app_localizations.dart';
import '../../../recording/data/providers.dart';
import '../../../recording/data/repositories/local_recording_repository.dart';
import '../../../recording/domain/entities/pending_metadata_field.dart';
import '../../../recording/domain/server_deletion_policy.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../../recording/presentation/notifiers/stopped_web_sends_provider.dart';
import '../../data/providers.dart';
import '../../data/services/upload_foreground_service.dart';
import '../../domain/repositories/connectivity_service.dart';
import '../../domain/repositories/sync_engine.dart';
import 'sync_state.dart';

const _kAutoUploadWifiOnlyKey = 'sync_auto_upload_wifi_only';
const _kAutoRemoveAfterUploadKey = 'sync_auto_remove_after_upload';

/// Whether discarding this local copy would destroy an edit that exists nowhere
/// else (ENG-416).
///
/// This is composed with [serverHasRecording] at the one call site rather than
/// folded into it. That predicate answers a factual question — does the server
/// hold this recording — and the heal paths pair it with a confirmed 404 before
/// erasing a row, where owing an edit is irrelevant. The cache asks a different
/// question that happens to share a term: does dropping this copy lose
/// anything.
///
/// **`failed_forbidden` is deliberately absent, and this is not an oversight.**
/// The other two terminal verdicts have an exit the user can reach from the
/// phone — a rename lifts [MetadataSyncStatus.failedConflict], any fresh edit
/// revives [MetadataSyncStatus.failedExhausted] with a new budget — so the edit
/// can still reach the server and the clear must not destroy it first. A
/// permission refusal has no such exit: the user cannot grant themselves
/// permission, so from this device the edit has no destination at all, exactly
/// like a row the server answered 404 for. Protecting it would leave a
/// recording that clearing the cache can never discard, with no way to abandon
/// the edit short of deleting the audio with it.
bool _wouldLoseAnUnsentEdit(String metadataSyncStatus) => const {
  MetadataSyncStatus.pending,
  MetadataSyncStatus.failedConflict,
  MetadataSyncStatus.failedExhausted,
}.contains(metadataSyncStatus);

/// What a cache clear left behind, by reason.
///
/// [keptUnsent] is the reassuring half: the server does not have this recording,
/// or does not have an edit to it, so the copy is the only one there is.
/// [keptUndeletable] is the other half: the server has it and the delete failed
/// anyway, which is space the clear promised and did not free.
typedef ClearCacheOutcome = ({int keptUnsent, int keptUndeletable});

final syncNotifierProvider = NotifierProvider<SyncNotifier, SyncState>(
  SyncNotifier.new,
);

class SyncNotifier extends Notifier<SyncState> {
  StreamSubscription<bool>? _connectivitySub;
  StreamSubscription<void>? _recordingsSub;
  bool _sawConnectivityEvent = false;
  bool _settingsTouched = false;
  late Future<bool> _settingsRead;
  late Future<bool> _connectivityRead;
  DateTime? _speedSampleTime;
  int _speedSampleBytes = 0;
  final Map<String, int> _fileProgress = {};

  ConnectivityService get _connectivity =>
      ref.read(connectivityServiceProvider);
  SyncEngine get _syncEngine => ref.read(syncEngineProvider);
  LocalRecordingRepository get _recordingRepo =>
      ref.read(localRecordingRepositoryProvider);
  UploadForegroundService get _uploadForegroundService =>
      ref.read(uploadForegroundServiceProvider);

  Future<AppLocalizations> _resolveLocalizations() async {
    final Locale locale =
        ref.read(localeProvider) ??
        WidgetsBinding.instance.platformDispatcher.locale;
    return AppLocalizations.delegate.load(locale);
  }

  @override
  SyncState build() {
    ref.onDispose(_cleanup);
    // Subscribe before the snapshot is asked for: onConnectivityChanged is a
    // broadcast stream with no replay, so a flip during its await would be lost.
    _connectivitySub = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
    _settingsRead = _succeeds(_loadSettings);
    _connectivityRead = _succeeds(_loadConnectivity);
    _recordingsSub = _recordingRepo.watchChanges().listen(
      (_) => _refreshPendingCount(),
    );
    ref.listen(
      authNotifierProvider.select((s) => s.currentUser?.id),
      (_, _) => _refreshPendingCount(),
    );
    ref.listen(webSendsBusyProvider, (_, _) => _refreshPendingCount());
    return const SyncState();
  }

  Future<bool> _succeeds(Future<void> Function() read) async {
    try {
      await read();
      return true;
    } on Object catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      return false;
    }
  }

  Future<bool> _firstReadingsDone() async {
    if (!await _settingsRead) _settingsRead = _succeeds(_loadSettings);
    if (!await _connectivityRead) {
      _connectivityRead = _succeeds(_loadConnectivity);
    }
    return await _settingsRead && await _connectivityRead;
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    // The user can reach the switches before this continuation lands (the
    // SharedPreferences singleton is already warm from startup, so the load
    // resolves *after* an updateSettings that came later). Their choice is
    // newer than the disk, and updateSettings persisted it anyway — one flag
    // covers both fields because SyncSettings always carries both.
    if (_settingsTouched) return;
    state = state.copyWith(
      autoUploadWifiOnly: prefs.getBool(_kAutoUploadWifiOnlyKey),
      autoRemoveAfterUpload: prefs.getBool(_kAutoRemoveAfterUploadKey),
    );
  }

  Future<void> _loadConnectivity() async {
    final online = await _connectivity.isOnline;
    // A live event during the await already set a fresher value; don't let the
    // now-stale snapshot clobber it.
    if (!_sawConnectivityEvent) {
      state = state.copyWith(isOnline: online, connectivityKnown: true);
    }

    await _refreshPendingCount();
  }

  void _onConnectivityChanged(bool online) {
    _sawConnectivityEvent = true;
    final wasOffline = !state.isOnline;
    state = state.copyWith(isOnline: online, connectivityKnown: true);

    if (online && (wasOffline || _heldForWifi)) {
      processQueue();
    }
  }

  Future<void> syncAll() async {
    await processQueue();
  }

  Future<void> syncOne(
    String recordingId, {
    void Function()? onNameAnswered,
  }) async {
    // Shared upload guard: syncOne and processQueue are mutually exclusive so
    // they cannot interleave shared state or start/stop the foreground service
    // concurrently. Bail if an upload op is already running. resetAndRetry must
    // NOT acquire this guard — it calls syncOne, and a re-entrant acquire would
    // make the inner syncOne bail and silently skip the upload.
    if (_isProcessing) {
      _askedWhileBusy = true;
      return;
    }
    _takeGuard();
    try {
      // An upload is running, so no verdict from an earlier blocked pass is
      // still true. processQueue bails on the shared guard without recomputing
      // it, and that stale verdict is what the chip would report.
      state = state.copyWith(
        uploadingId: recordingId,
        syncProgress: 0,
        clearBlockReason: true,
      );
      _fileProgress.clear();

      try {
        final recording = await _recordingRepo.getRecordingById(recordingId);
        if (recording == null) return;

        state = state.copyWith(
          currentFileName: recording.title,
          totalQueueSizeBytes: recording.fileSizeBytes,
          totalUploadedBytes: 0,
          uploadSpeedBps: 0,
        );

        _speedSampleTime = DateTime.now();
        _speedSampleBytes = 0;

        await _syncEngine.uploadSingle(
          recordingId,
          deleteAfterUpload: state.autoRemoveAfterUpload,
          onProgress: _onUploadProgress,
          onNameAnswered: onNameAnswered,
        );

        state = state.copyWith(
          syncProgress: 100,
          clearUploadingId: true,
          clearCurrentFileName: true,
          lastSyncAt: DateTime.now(),
          lastSentAt: _syncEngine.lastSentAt,
        );
      } on Exception {
        state = state.copyWith(
          clearUploadingId: true,
          clearCurrentFileName: true,
          syncProgress: 0,
        );
      }

      await _refreshPendingCount();
    } finally {
      _isProcessing = false;
      unawaited(_answerAsksMadeWhileBusy());
    }
  }

  Future<void> retryFailed() async {
    await processQueue();
  }

  Future<void> resetAndRetry(String recordingId) async {
    await _recordingRepo.resetRetryCount(recordingId);
    await _refreshPendingCount();
    final answered = Completer<void>();
    void answer() {
      if (!answered.isCompleted) answered.complete();
    }

    final send = syncOne(recordingId, onNameAnswered: answer);
    unawaited(send.whenComplete(answer));
    await answered.future;
  }

  /// Both flags are persisted: they were state-only, so a device parked on
  /// cellular got the Wi-Fi-only default back on every relaunch and its queue
  /// never drained (ENG-355).
  Future<void> updateSettings(SyncSettings settings) async {
    _settingsTouched = true;
    state = state.copyWith(
      autoUploadWifiOnly: settings.autoUploadWifiOnly,
      autoRemoveAfterUpload: settings.autoRemoveAfterUpload,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAutoUploadWifiOnlyKey, settings.autoUploadWifiOnly);
    await prefs.setBool(
      _kAutoRemoveAfterUploadKey,
      settings.autoRemoveAfterUpload,
    );
    if (_heldForWifi && !settings.autoUploadWifiOnly) await processQueue();
  }

  Future<int> getLocalStorageUsed() async {
    if (kIsWeb) return 0;

    final all = await _recordingRepo.getAllLocalRecordings();
    final sizes = await Future.wait(all.map((r) => _fileSize(r.localFilePath)));
    return sizes.fold<int>(0, (sum, n) => sum + n);
  }

  Future<int> _fileSize(String path) async {
    try {
      if (await file_ops.fileExists(path)) {
        return await file_ops.fileLength(path);
      }
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
    }
    return 0;
  }

  Future<({int usedBytes, int freeBytes, int totalBytes})>
  getStorageSnapshot() async {
    final results = await Future.wait([
      getLocalStorageUsed(),
      disk_space.getFreeBytes(),
      disk_space.getTotalBytes(),
    ]);
    return (
      usedBytes: results[0],
      freeBytes: results[1],
      totalBytes: results[2],
    );
  }

  /// Drops the local copies the server already has and reports what stayed on
  /// the device, split by why it stayed.
  ///
  /// A recording the server never received exists nowhere else, so it is kept —
  /// clearing the cache used to delete it and an hour-long story was lost that
  /// way (ENG-407). A recording that still owes the server an edit is kept for
  /// the same reason, even though the audio is safe: the edit exists only here
  /// (ENG-416, see [_wouldLoseAnUnsentEdit]).
  ///
  /// A row is removed only once its file is actually gone. The row is the only
  /// handle on that file — the storage figure and every later clear walk the
  /// rows — so dropping it after a failed delete would strand the audio on disk
  /// for good and report space that was never freed. A kept row with its file
  /// is consistent, and the next clear retries it.
  ///
  /// The two reasons are reported apart because they are different news
  /// (ENG-417). "The server does not have this yet" reassures; "I could not
  /// delete this" is space the user asked for and did not get. A single total
  /// says one of them and hides the other.
  Future<ClearCacheOutcome> clearLocalCache() async {
    if (kIsWeb) return (keptUnsent: 0, keptUndeletable: 0);

    final all = await _recordingRepo.getAllLocalRecordings();
    final discardable = all
        .where(
          (r) =>
              serverHasRecording(
                serverId: r.serverId,
                uploadStatus: r.uploadStatus,
              ) &&
              !_wouldLoseAnUnsentEdit(r.metadataSyncStatus),
        )
        .toList();

    final deleted = await Future.wait(
      discardable.map((r) => _tryDeleteFile(r.localFilePath)),
    );
    final removableIds = [
      for (var i = 0; i < discardable.length; i++)
        if (deleted[i]) discardable[i].id,
    ];
    await _recordingRepo.deleteRecordingsByIds(removableIds);

    await _refreshPendingCount();
    return (
      keptUnsent: all.length - discardable.length,
      keptUndeletable: discardable.length - removableIds.length,
    );
  }

  /// Deletes [path], reporting and swallowing any failure. Returns whether the
  /// file is gone — an absent file is a success, since `deleteFile` checks
  /// existence first and never throws for one.
  Future<bool> _tryDeleteFile(String path) async {
    try {
      await ref.read(deleteFileProvider)(path);
      return true;
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      return false;
    }
  }

  bool _isProcessing = false;
  bool _askedWhileBusy = false;
  bool _askedWhatWaitsWhileBusy = false;
  int _sendsStarted = 0;

  void _takeGuard() {
    _isProcessing = true;
    _askedWhileBusy = false;
    _askedWhatWaitsWhileBusy = false;
    _sendsStarted++;
  }

  bool get _heldForWifi => state.blockReason == SyncBlockReason.wifiOnly;

  Future<void> processQueue() async {
    if (ref.read(recordingSessionNotifierProvider).isInProgress) return;
    if (!state.isOnline) {
      // Being offline is its own (already visible) condition; don't leave a
      // stale Wi-Fi-only verdict behind to be reported instead.
      state = state.copyWith(clearBlockReason: true);
      // Refuse the drain, but still report the queue honestly — callers change
      // its contents and then ask for a pass (the list's bulk retry does, and
      // works offline by design). The Wi-Fi-only branch inside _runQueue
      // refreshes before it blocks, for the same reason (ENG-404).
      await _refreshPendingCount();
      return;
    }
    // Shared upload guard (see syncOne): bail if an upload op is already in
    // flight so concurrent runs can't stop the foreground service mid-upload.
    if (_isProcessing) {
      _askedWhileBusy = true;
      return;
    }
    _takeGuard();
    try {
      await _runQueue();
    } finally {
      _isProcessing = false;
    }
    await _answerAsksMadeWhileBusy();
  }

  Future<void> _answerAsksMadeWhileBusy() async {
    if (_askedWhileBusy) return processQueue();
    if (_askedWhatWaitsWhileBusy) return sendWhatWaits();
  }

  /// The pass the app starts by itself on Android, where every pass raises the
  /// upload notification: with nothing to send there is no pass at all.
  Future<void> sendWhatWaits() async {
    if (!await _firstReadingsDone()) return;
    if (_isProcessing) {
      _askedWhatWaitsWhileBusy = true;
      return;
    }
    if (ref.read(recordingSessionNotifierProvider).isInProgress) return;
    if (!state.isOnline) return;

    final sendsBefore = _sendsStarted;
    final waits = await _syncEngine.hasSomethingToSend();
    // A send that started during the look may have taken what it found.
    if (_sendsStarted != sendsBefore) return sendWhatWaits();
    if (waits) await processQueue();
  }

  Future<void> _runQueue() async {
    await _refreshPendingCount();

    final isWifi = await _connectivity.isOnWifi;
    // The engine applies this policy too, but by returning quietly — and the
    // caller then wrote lastSyncAt for a queue that never ran. Decide here so
    // no run is reported, no foreground service is raised, and the UI can tell
    // the user why nothing moved (ENG-355).
    if (state.autoUploadWifiOnly && !isWifi) {
      // The gate holds back the uploads, not the metadata outbox (ENG-403):
      // this return is what the engine's own exemption would never be reached
      // through, so the drain is asked for explicitly here. `blockReason` still
      // says Wi-Fi, and truthfully — it describes the uploads, which really are
      // waiting. `lastSyncAt` and `syncProgress` stay untouched: they would
      // report a queue run that did not happen. The count is refreshed after
      // the drain because it now includes pending edits (ENG-418), and this
      // branch is one where they really do go up — leaving the pre-gate number
      // would keep counting an edit that just landed.
      await _syncEngine.processPendingMetadata();
      await _refreshPendingCount();
      state = state.copyWith(blockReason: SyncBlockReason.wifiOnly);
      return;
    }
    state = state.copyWith(clearBlockReason: true);

    final pending = await _recordingRepo.getPendingUploadsOf(
      ref.read(authNotifierProvider).currentUser?.id,
    );
    final totalBytes = pending.fold(0, (sum, r) => sum + r.fileSizeBytes);

    _fileProgress.clear();

    if (pending.isNotEmpty) {
      state = state.copyWith(
        uploadingId: pending.first.id,
        currentFileName: pending.first.title,
        syncProgress: 0,
        totalQueueSizeBytes: totalBytes,
        totalUploadedBytes: 0,
        uploadSpeedBps: 0,
      );
    }

    _speedSampleTime = DateTime.now();
    _speedSampleBytes = 0;

    final concurrency = isWifi ? 3 : 1;

    // Keep the Android process alive while the queue runs so uploads continue
    // when the app is minimized; the foreground service is declared with
    // stopWithTask, so a swipe-away ends it (the queue resumes from the saved
    // offset on next launch). No-op on iOS/web. The title resolver only runs on
    // Android (inside start, after the platform guard).
    await _uploadForegroundService.start(
      titleResolver: () async =>
          (await _resolveLocalizations()).upload_inProgressNotificationTitle,
      body: pending.isNotEmpty ? (pending.first.title ?? '') : '',
    );
    try {
      await _syncEngine.processQueue(
        deleteAfterUpload: state.autoRemoveAfterUpload,
        wifiOnly: state.autoUploadWifiOnly,
        maxConcurrency: concurrency,
        onProgress: _onUploadProgress,
      );
    } finally {
      await _uploadForegroundService.stop();
    }

    await _refreshPendingCount();

    state = state.copyWith(
      clearUploadingId: true,
      clearCurrentFileName: true,
      syncProgress: 100,
      lastSyncAt: DateTime.now(),
      lastSentAt: _syncEngine.lastSentAt,
      totalUploadedBytes: totalBytes,
      uploadSpeedBps: 0,
    );
  }

  void _onUploadProgress(String recordingId, int bytesSent, int totalBytes) {
    if (totalBytes <= 0) return;

    _fileProgress[recordingId] = bytesSent;
    final totalSent = _fileProgress.values.fold(0, (a, b) => a + b);

    final now = DateTime.now();
    final elapsed = now.difference(_speedSampleTime ?? now);

    if (elapsed.inSeconds >= 2) {
      final bytesDelta = totalSent - _speedSampleBytes;
      final speed = bytesDelta / elapsed.inMilliseconds * 1000;
      state = state.copyWith(uploadSpeedBps: speed > 0 ? speed : 0);
      _speedSampleTime = now;
      _speedSampleBytes = totalSent;
    }

    state = state.copyWith(
      uploadingId: recordingId,
      syncProgress: state.totalQueueSizeBytes > 0
          ? (totalSent * 100 ~/ state.totalQueueSizeBytes)
          : 0,
      totalUploadedBytes: totalSent,
    );
  }

  /// The header's number is every recording with work still outstanding: an
  /// upload to send, a metadata edit to push, or both (ENG-418). The union is by
  /// recording id, so the row that owes both — what
  /// `replaceAudioAndQueueResend` writes — is counted once.
  ///
  /// Only `pending` edits count, which is exactly what the drain will pick up.
  /// A terminal edit needs the user, not another pass, and the upload queue
  /// already draws that line the same way: `getPendingUploadsOf` leaves its own
  /// terminal states out so the badge never counts work no drain can move
  /// (ENG-377). The card's metadata mark is what surfaces those.
  ///
  /// [SyncState.totalQueueSizeBytes] deliberately stays the uploads' sum. It is
  /// the "how much is left to transfer" figure, and a metadata PATCH is a few
  /// hundred bytes — adding the audio size of a recording the server already
  /// holds would inflate it by a file that is never going up.
  Future<void> _refreshPendingCount() async {
    final userId = ref.read(authNotifierProvider).currentUser?.id;
    final (pending, owingEdits, unfinished) = await (
      _recordingRepo.getPendingUploadsOf(userId),
      _recordingRepo.getPendingMetadataSyncsOf(userId),
      _countUnfinishedOf(userId),
    ).wait;
    if (ref.read(authNotifierProvider).currentUser?.id != userId) return;
    final totalBytes = pending.fold(0, (sum, r) => sum + r.fileSizeBytes);
    final owing = {...pending.map((r) => r.id), ...owingEdits.map((r) => r.id)};
    state = state.copyWith(
      pendingCount: owing.length,
      pendingUploadCount: pending.length,
      stoppedCount: unfinished.stopped,
      webSendingCount: unfinished.webSending,
      totalQueueSizeBytes: totalBytes,
    );
  }

  Future<({int stopped, int webSending})> _countUnfinishedOf(
    String? userId,
  ) async {
    if (userId == null) return (stopped: 0, webSending: 0);
    if (!ref.read(isWebPlatformProvider)) {
      final stopped = await _recordingRepo.countStoppedOf(userId);
      return (stopped: stopped, webSending: 0);
    }
    final rows = await _recordingRepo.getPendingWebUploads();
    final busy = ref.read(webSendsBusyProvider);
    final leaving = ref.read(webSendsLeavingProvider);
    final own = rows.where((r) => r.userId == userId).toList();
    return (
      stopped: own.where((r) => !busy.contains(r.id)).length,
      webSending: own
          .where((r) => busy.contains(r.id) && !leaving.contains(r.id))
          .length,
    );
  }

  void _cleanup() {
    _connectivitySub?.cancel();
    _recordingsSub?.cancel();
  }
}
