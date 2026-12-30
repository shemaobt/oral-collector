import 'dart:async' as async;
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:http/http.dart' as http show ClientException, Response;
import 'package:logging/logging.dart';

import '../../../../core/config/upload_retry_policy.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart'
    show
        AppException,
        ConflictException,
        ForbiddenException,
        NetworkException,
        ParseException,
        TimeoutException,
        UnauthorizedException,
        ValidationException;
import '../../../../core/network/authenticated_client.dart';
import '../../../../core/network/error_boundary.dart';
import '../../../../core/network/response_decoder.dart';
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../core/serialization/safe_read.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/utils/recording_title.dart';
import '../../../recording/data/recording_file_path.dart';
import '../../../recording/data/repositories/local_recording_repository.dart';
import '../../../recording/data/services/owed_removal_sender.dart';
import '../../../recording/domain/entities/pending_metadata_field.dart';
import '../../../recording/domain/entities/review_flag.dart';
import '../../../recording/domain/entities/server_recording.dart';
import '../../../recording/domain/own_server_recording.dart';
import '../../../recording/domain/repositories/recording_api_repository.dart';
import '../../../recording/domain/upload_refusal.dart';
import '../../../recording/domain/upload_stop_cause.dart';
import '../../../storyteller/data/repositories/local_storyteller_repository.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../storyteller/domain/storyteller_fields_differing.dart';
import '../../domain/repositories/connectivity_service.dart';
import '../../domain/repositories/sync_engine.dart';
import '../pending_metadata_request.dart';
import '../services/abandoned_creates_store.dart';
import '../services/resumable_upload_service.dart';
import '../services/upload_downloader.dart';

const List<Duration> _kBackoffLadder = [
  Duration(seconds: 5),
  Duration(seconds: 15),
  Duration(seconds: 30),
  Duration(seconds: 60),
];

const double _kBackoffJitterFraction = 0.5;

/// Retry backoff for [attempt] (1-based): the [_kBackoffLadder] rung plus
/// additive random jitter in `[0, base * _kBackoffJitterFraction]`. The jitter
/// de-synchronizes retries from devices that failed at the same instant so they
/// don't realign on one schedule; it never shortens the delay below the rung.
/// Attempts past the ladder saturate at the last rung.
Duration backoffWithJitter(int attempt, Random random) {
  final index = (attempt - 1).clamp(0, _kBackoffLadder.length - 1);
  final base = _kBackoffLadder[index];
  final maxJitterMs = (base.inMilliseconds * _kBackoffJitterFraction).round();
  final jitterMs = maxJitterMs <= 0 ? 0 : random.nextInt(maxJitterMs + 1);
  return base + Duration(milliseconds: jitterMs);
}

/// Outcome of a single `_uploadRecording` attempt. `processQueue` uses it to
/// decide whether to re-probe connectivity (only on [failed]).
enum _UploadOutcome { uploaded, skipped, failed }

enum _StorytellerSend { sent, waiting, noSession }

class _StorytellerListUnread implements Exception {
  const _StorytellerListUnread(this.cause);

  final Exception cause;

  @override
  String toString() => '_StorytellerListUnread(${cause.runtimeType})';
}

class _UploadStopped {
  const _UploadStopped();
}

class _SenderLeft {
  const _SenderLeft();
}

class SyncEngineImpl implements SyncEngine {
  static final _log = Logger('SyncEngine');

  final LocalRecordingRepository _recordingRepo;
  final LocalStorytellerRepository _storytellerRepo;
  final ConnectivityService _connectivity;
  final AuthenticatedClient _client;
  final String? Function() _signedInUserId;
  final DateTime Function() _now;

  /// The metadata drain goes through the API repository rather than [_client]
  /// so it inherits the one place that knows what `PATCH /recordings/{id}`
  /// means: 403 as a refusal, 409 as a name clash, and the review flags the
  /// server recomputes on every accepted write (ENG-403).
  final RecordingApiRepository _recordingApi;
  late final ResumableUploadService _uploadService;
  late final OwedRemovalSender _owedRemovals;

  static const Duration _apiTimeout = Duration(seconds: 30);
  static const int _automaticTitleRefusals = 3;
  static const Duration _undoWindow = Duration(seconds: 30);
  static const Duration _refusedStorytellerWait = Duration(minutes: 15);

  final AbandonedCreatesStore _abandonedCreates;

  final Random _random = Random();
  bool _isProcessing = false;
  bool _createLeftEditsOwed = false;
  final _attempts = <String, Object>{};
  final _onWire = <String, ({Map<String, dynamic> body, String sender})>{};
  final _storytellerSends = <String, Future<_StorytellerSend>>{};
  final _refusedStorytellers = <String, ({String body, DateTime at})>{};
  Future<void> _saving = Future.value();
  DateTime? _lastSentAt;

  SyncEngineImpl({
    required LocalRecordingRepository recordingRepo,
    required LocalStorytellerRepository storytellerRepo,
    required ConnectivityService connectivity,
    required AuthenticatedClient client,
    required RecordingApiRepository recordingApi,
    required String? Function() signedInUserId,
    UploadDownloader? uploadDownloader,
    AbandonedCreatesStore? abandonedCreates,
    DateTime Function() now = DateTime.now,
  }) : _abandonedCreates = abandonedCreates ?? AbandonedCreatesStore(),
       _recordingRepo = recordingRepo,
       _now = now,
       _signedInUserId = signedInUserId,
       _storytellerRepo = storytellerRepo,
       _connectivity = connectivity,
       _client = client,
       _recordingApi = recordingApi {
    _owedRemovals = OwedRemovalSender(
      localRepo: _recordingRepo,
      apiRepo: _recordingApi,
      signedInUserId: _signedInUserId,
      now: _now,
    );
    _uploadService = ResumableUploadService(
      client: _client,
      recordingRepo: _recordingRepo,
      downloader: uploadDownloader,
    );
  }

  @override
  bool get isProcessing => _isProcessing;

  @override
  DateTime? get lastSentAt => _lastSentAt;

  bool _isWithinBackoffWindow(int retryCount, DateTime? lastRetryAt) {
    if (retryCount <= 0 || lastRetryAt == null) return false;
    final elapsed = DateTime.now().difference(lastRetryAt);
    return !elapsed.isNegative &&
        elapsed < backoffWithJitter(retryCount, _random);
  }

  // A row still in `uploading` is either in flight now or was reclaimed at
  // startup (resetStuckUploading); the drain must not start a second attempt
  // for it.
  bool _isUploadDue(LocalRecording recording) =>
      recording.retryCount < kMaxUploadRetries &&
      recording.uploadStatus != 'uploading' &&
      !_isWithinBackoffWindow(recording.retryCount, recording.lastRetryAt);

  @override
  Future<bool> hasSomethingToSend() async {
    final userId = _signedInUserId();
    if (userId == null) return false;
    return await _recordingRepo.requeueFilesBackOf(userId) > 0 ||
        await _hasStorytellerDue(userId) ||
        await _hasUploadDue(userId) ||
        await _hasEditDue(userId) ||
        await _owedRemovals.hasDue(userId);
  }

  Future<bool> _hasStorytellerDue(String userId) async =>
      (await _storytellerRepo.getPendingSyncs()).any(
        (row) =>
            row.createdByUserId == userId &&
            !_isWithinBackoffWindow(row.retryCount, row.lastRetryAt) &&
            !_wasJustRefused(row),
      );

  Future<bool> _hasUploadDue(String userId) async {
    final pending = await _recordingRepo.getPendingUploadsOf(userId);
    for (final row in pending.where(_isUploadDue)) {
      if (!await _waitsForStoryteller(row)) return true;
    }
    return false;
  }

  Future<bool> _waitsForStoryteller(LocalRecording row) async {
    final storytellerId = row.storytellerId;
    return (row.serverId ?? '').isEmpty &&
        storytellerId != null &&
        storytellerId.isNotEmpty &&
        await _resolveStorytellerServerId(storytellerId) == null;
  }

  Future<bool> _hasEditDue(String userId) async {
    final pending = await _recordingRepo.getPendingMetadataSyncsOf(userId);
    for (final row in pending) {
      if (_isWithinBackoffWindow(
        row.metadataRetryCount,
        row.metadataLastRetryAt,
      )) {
        continue;
      }
      final owed = decodePendingMetadataFields(row.pendingMetadataJson);
      final (row: _, :fields) = await readyToSend(row, owed, _storytellerRepo);
      if (owed.isEmpty || fields.isNotEmpty) return true;
    }
    return false;
  }

  @override
  Future<void> processQueue({
    bool deleteAfterUpload = false,
    bool wifiOnly = false,
    int maxConcurrency = 1,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
  }) async {
    // Set the guard before any await so two rapid callers can't both pass the
    // check while one is mid-connectivity-probe. The previous ordering left a
    // window where a second processQueue() entered before the first set the
    // flag, doubling the work and racing the coordinator's resume.
    if (_isProcessing) return;
    _isProcessing = true;
    _createLeftEditsOwed = false;
    try {
      final online = await _connectivity.isOnline;
      if (!online) return;

      try {
        await _removeAbandonedCreates();
      } on PlatformException catch (e) {
        _log.warning('abandoned creates not read', e);
      }

      // Above the Wi-Fi gate on purpose (ENG-403): that preference exists to
      // keep megabytes of audio off a metered connection, and a metadata PATCH
      // is a few hundred bytes. The product rule is that an edit goes up when
      // the connection returns, not when Wi-Fi does.
      final audioAllowed = !wifiOnly || await _connectivity.isOnWifi;
      await _processPendingMetadata(
        audioAllowed: audioAllowed,
        deleteAfterUpload: deleteAfterUpload,
      );

      if (!audioAllowed) {
        await _owedRemovals.run();
        return;
      }

      if (await _processPendingStorytellers()) {
        await _processPendingMetadata(
          audioAllowed: audioAllowed,
          deleteAfterUpload: deleteAfterUpload,
        );
      }

      await _recordingRepo.requeueFilesBackOf(_signedInUserId());
      final pending = await _recordingRepo.getPendingUploadsOf(
        _signedInUserId(),
      );

      final eligible = pending.where(_isUploadDue).toList();

      if (maxConcurrency <= 1) {
        await _drainSerially(
          eligible,
          wifiOnly: wifiOnly,
          deleteAfterUpload: deleteAfterUpload,
          onProgress: onProgress,
        );
      } else {
        await _drainConcurrently(
          eligible,
          maxConcurrency: maxConcurrency,
          wifiOnly: wifiOnly,
          deleteAfterUpload: deleteAfterUpload,
          onProgress: onProgress,
        );
      }
      if (_createLeftEditsOwed) {
        await _processPendingMetadata(
          audioAllowed: audioAllowed,
          deleteAfterUpload: deleteAfterUpload,
        );
      }
      await _owedRemovals.run();
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _drainSerially(
    List<LocalRecording> eligible, {
    required bool wifiOnly,
    required bool deleteAfterUpload,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
  }) async {
    for (final recording in eligible) {
      // The Wi-Fi-only policy is a network-TYPE constraint: a Wi-Fi→cellular
      // switch keeps uploads succeeding, so it can't be inferred from an
      // upload outcome — it must be re-checked per item. Reachability
      // (isOnline), by contrast, surfaces as an upload failure, so it is
      // sampled once at the gate and only re-probed after a failure
      // (ENG-125).
      if (wifiOnly && !await _connectivity.isOnWifi) break;

      final outcome = await _uploadRecording(
        recording,
        senderOf: uploadSenderOf,
        deleteAfterUpload: deleteAfterUpload,
        onProgress: onProgress,
      );

      if (await _failedAndOffline(outcome)) break;
    }
  }

  Future<void> _drainConcurrently(
    List<LocalRecording> eligible, {
    required int maxConcurrency,
    required bool wifiOnly,
    required bool deleteAfterUpload,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
  }) async {
    var index = 0;
    final active = <Future<void>>[];
    // Set once we should stop the pass (Wi-Fi-only policy broken, or an
    // upload failed and a re-probe confirms we are offline); it stops
    // admitting new uploads while the in-flight ones drain.
    var stopAdmitting = false;

    while (index < eligible.length || active.isNotEmpty) {
      while (!stopAdmitting &&
          index < eligible.length &&
          active.length < maxConcurrency) {
        // Re-check the Wi-Fi-only policy per admit: a Wi-Fi→cellular switch
        // keeps uploads succeeding, so it can't be inferred from outcomes
        // (see the serial loop for the isOnline/isOnWifi rationale).
        if (wifiOnly && !await _connectivity.isOnWifi) {
          stopAdmitting = true;
          break;
        }
        final recording = eligible[index++];
        late final Future<void> entry;
        entry =
            _uploadRecording(
                  recording,
                  senderOf: uploadSenderOf,
                  deleteAfterUpload: deleteAfterUpload,
                  onProgress: onProgress,
                )
                .then((outcome) async {
                  if (await _failedAndOffline(outcome)) stopAdmitting = true;
                })
                .whenComplete(() => active.remove(entry));
        active.add(entry);
      }

      if (active.isNotEmpty) {
        await Future.any(active);
      } else {
        break;
      }
    }
  }

  Future<bool> _failedAndOffline(_UploadOutcome outcome) async =>
      outcome == _UploadOutcome.failed && !await _connectivity.isOnline;

  @override
  Future<void> uploadSingle(
    String recordingId, {
    bool deleteAfterUpload = false,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
    void Function()? onNameAnswered,
  }) async {
    final recording = await _recordingRepo.getRecordingById(recordingId);
    if (recording == null) return;

    final online = await _connectivity.isOnline;
    if (!online) return;

    await _uploadRecording(
      recording,
      senderOf: uploadSenderOf,
      deleteAfterUpload: deleteAfterUpload,
      onProgress: onProgress,
      onNameAnswered: onNameAnswered ?? _noOp,
    );
  }

  static void _noOp() {}

  @override
  void stopUpload(String recordingId) {
    _attempts.remove(recordingId);
    final wire = _onWire[recordingId];
    if (wire == null) return;
    async.unawaited(
      _keepAbandoned((
        localId: recordingId,
        serverId: null,
        body: wire.body,
        userId: wire.sender,
        at: _now(),
      )),
    );
  }

  Future<void> _keepAbandoned(AbandonedCreate abandoned) =>
      _saving = _saving.then((_) async {
        try {
          await _abandonedCreates.add(abandoned);
        } on PlatformException catch (e) {
          _log.warning('abandoned create ${abandoned.localId} not saved', e);
        }
      });

  void _throwIfSenderLeft(String sender) {
    if (sender != _signedInUserId()) throw const _SenderLeft();
  }

  void _throwIfStopped(String id, Object attempt) {
    if (!identical(_attempts[id], attempt)) throw const _UploadStopped();
  }

  Future<({String path, String sender})?> _pathToSend(
    String id,
    String? Function(LocalRecording row) senderOf,
  ) async {
    final fresh = await _recordingRepo.getRecordingById(id);
    if (fresh == null) return null;
    final sender = senderOf(fresh);
    if (sender == null || sender != _signedInUserId()) return null;
    return (path: fresh.localFilePath, sender: sender);
  }

  Future<_UploadOutcome> _uploadRecording(
    LocalRecording queued, {
    required String? Function(LocalRecording row) senderOf,
    bool deleteAfterUpload = false,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
    void Function() onNameAnswered = _noOp,
  }) async {
    final id = queued.id;
    final attempt = _attempts[id] = Object();
    try {
      return await _sendRecording(
        queued,
        attempt,
        senderOf: senderOf,
        deleteAfterUpload: deleteAfterUpload,
        onProgress: onProgress,
        onNameAnswered: onNameAnswered,
      );
    } on _UploadStopped {
      return _UploadOutcome.skipped;
    } on _SenderLeft {
      await _putBack(queued);
      return _UploadOutcome.skipped;
    } finally {
      if (identical(_attempts[id], attempt)) _attempts.remove(id);
    }
  }

  Future<_UploadOutcome> _sendRecording(
    LocalRecording queued,
    Object attempt, {
    required String? Function(LocalRecording row) senderOf,
    required bool deleteAfterUpload,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
    required void Function() onNameAnswered,
  }) async {
    final id = queued.id;
    final toSend = await _pathToSend(id, senderOf);
    if (toSend == null) return _UploadOutcome.skipped;
    final (path: localFilePath, :sender) = toSend;
    try {
      final resolvedPath = await resolveRecordingFile(localFilePath);
      if (resolvedPath == null) {
        _log.warning('local audio file missing for $id');
        await _markPermanentlyFailed(id, status: 'failed_missing_file');
        return _UploadOutcome.skipped;
      }
      if (resolvedPath != localFilePath) {
        await _recordingRepo.updateRecording(
          id,
          LocalRecordingsCompanion(localFilePath: Value(resolvedPath)),
        );
      }

      final recording = await _recordingRepo.getRecordingById(id);
      if (recording == null) return _UploadOutcome.skipped;

      await _recordingRepo.markAsUploading(id);

      String serverId;

      if (recording.serverId != null && recording.serverId!.isNotEmpty) {
        serverId = recording.serverId!;
      } else {
        // Pre-flight, not a diagnosis of the refusal: the create call requires
        // a sufficient description and the client owns the same rule, so a row
        // that predates it (or a split child that inherited a short parent
        // description) is refused here instead of spending a round-trip to be
        // told. Deliberately not inferred from the 422 — other things 422 on
        // this endpoint, and a wrong explanation is worse than none.
        if (!isDescriptionSufficient(recording.description)) {
          _log.warning('description too short to create $id');
          await _markPermanentlyFailed(id, status: 'failed_description');
          return _UploadOutcome.failed;
        }

        final subcategoryId =
            (recording.subcategoryId != null &&
                recording.subcategoryId!.isNotEmpty)
            ? recording.subcategoryId
            : 'unclassified';
        final createBody = <String, dynamic>{
          'project_id': recording.projectId,
          'genre_id': recording.genreId,
          'subcategory_id': subcategoryId,
          'title': recording.title,
          'description': recording.description,
          'duration_seconds': recording.durationSeconds,
          'file_size_bytes': recording.fileSizeBytes,
          'format': recording.format,
          'recorded_at': recording.recordedAt.toUtc().toIso8601String(),
          'client_key': recording.id,
        };
        _addOptionalCreateFields(createBody, recording);
        final storytellerId = await _withoutLostTemporaryStoryteller(recording);
        if (storytellerId != null && storytellerId.isNotEmpty) {
          final resolvedStorytellerId = await _resolveStorytellerServerId(
            storytellerId,
          );
          if (resolvedStorytellerId == null) {
            _log.info(
              'skipping recording $id, referenced storyteller '
              '$storytellerId is not yet synced',
            );
            // Undo the optimistic markAsUploading so the row stays drain-eligible
            // once the storyteller syncs. Without this the uploading-skip in
            // processQueue would strand it until the next app restart.
            await _recordingRepo.updateRecording(
              id,
              const LocalRecordingsCompanion(uploadStatus: Value('local')),
            );
            return _UploadOutcome.skipped;
          }
          createBody['storyteller_id'] = resolvedStorytellerId;
        }
        // Only *this* call deduplicates on (project_id, title), so only a 409
        // here is a name clash. Handled inline rather than in a catch arm: a
        // 409 raised anywhere else below (confirm-upload) has no rename that
        // could clear it, and parking those rows in failed_conflict would offer
        // the user an exit that leads straight back here.
        final created = await _createOnServer(
          recording,
          createBody,
          sender,
          attempt,
        );
        if (created == null) {
          onNameAnswered();
          return _UploadOutcome.failed;
        }
        await _throwIfStoppedKeeping(id, attempt, sender, created.id);
        serverId = created.id;
        final createdFlags = created.flags;

        // The create response, or the server's own copy adopted after a lost
        // answer (ENG-3288), is the first time the server states what this
        // recording still owes, and it recomputes before answering (ENG-373).
        // Stored in the same write as the `serverId` on purpose: the two facts
        // arrive together, and from the moment the `serverId` lands
        // the flags are what the pendency rule reads (ENG-379) — a second,
        // later write would leave a window where an uploaded recording reads as
        // complete. Extending `markAsUploaded` would open exactly that window,
        // and would lose the flags entirely when the transfer fails even though
        // the server already knows them.
        //
        // `readReviewFlagsOrNull` cannot throw, so joining it to the `serverId`
        // write adds no way for this to cost the upload.
        await _recordingRepo.updateRecording(
          id,
          LocalRecordingsCompanion(
            serverId: Value(serverId),
            reviewFlagsJson: _storedFlags(createdFlags),
          ),
        );
        _createLeftEditsOwed |= await _recordingRepo.oweEditsSince(
          created.sent,
          editedBy: sender,
        );
        if (await _audioOwed(id)) {
          await _putBack(queued);
          return _UploadOutcome.skipped;
        }
        onNameAnswered();
      }

      _throwIfSenderLeft(sender);
      final uploadResult = await _uploadService.upload(
        recordingId: id,
        serverId: serverId,
        localFilePath: resolvedPath,
        format: recording.format,
        fileSizeBytes: recording.fileSizeBytes,
        onProgress: onProgress != null
            ? (sent, total) => onProgress(id, sent, total)
            : null,
      );

      if (uploadResult.pausedByRecording) {
        await _recordingRepo.updateRecording(
          id,
          const LocalRecordingsCompanion(uploadStatus: Value('local')),
        );
        return _UploadOutcome.skipped;
      }

      if (!uploadResult.success) throw uploadResult.failure;

      _throwIfSenderLeft(sender);
      final confirmBody = <String, dynamic>{};
      if (uploadResult.clientCrc32c != null) {
        confirmBody['crc32c'] = uploadResult.clientCrc32c;
      }

      final confirmResponse = await _client
          .post(
            '/api/oc/recordings/$serverId/confirm-upload',
            body: confirmBody,
          )
          .timeout(_apiTimeout);

      if (confirmResponse.statusCode == 400) {
        _log.warning('confirm-upload refused the audio of $id');
        await _markPermanentlyFailed(
          id,
          status: refusalStatusFor(readErrorCode(confirmResponse)),
        );
        return _UploadOutcome.failed;
      }

      final confirmData = decodeObject(confirmResponse);
      final gcsUrl = readStringOrNull(confirmData, 'gcs_url');

      await _recordingRepo.markAsUploaded(
        id,
        serverId,
        gcsUrl,
        _sendTimeOf(confirmData) ?? _now(),
      );
      _lastSentAt = _now();

      if (deleteAfterUpload && !kIsWeb) {
        await file_ops.deleteFile(resolvedPath);
      }
      return _UploadOutcome.uploaded;
    } on UnauthorizedException catch (e) {
      _log.info('upload of $id waits for a session', e);
      await _putBack(queued);
      return _UploadOutcome.skipped;
    } on AppException catch (e, st) {
      // Retry decision by the typed flag (ENG-103), not by exception subtype.
      if (e.retryable) {
        _log.warning('retryable upload failure for $id', e);
        await _recordingRepo.markAsFailed(id, cause: _stopCauseOf(e));
      } else {
        // Warning, not severe: non-retryable here is dominated by expected
        // conditions (a 403, server validation/conflict), so keep it off the
        // reporter. Genuinely malformed payloads surface via the
        // FormatException arm below.
        _log.warning('permanent upload failure for $id', e, st);
        await _markPermanentlyFailed(id, cause: _stopCauseOf(e));
      }
    } on FormatException catch (e, st) {
      // Server returned a non-JSON body. Retrying won't help; mark terminal.
      _log.severe('response parse error for $id', e, st);
      await _markPermanentlyFailed(id);
    } on Exception catch (e, st) {
      // Transport faults (socket/timeout/filesystem) and other transient
      // Exception subtypes → retry. Programmer errors (Error subtypes like
      // TypeError, StateError) are NOT caught here — they propagate as bugs.
      _log.warning('unexpected error uploading $id', e, st);
      await _recordingRepo.markAsFailed(id, cause: _stopCauseOf(e));
    }
    return _UploadOutcome.failed;
  }

  static UploadStopCause _stopCauseOf(Exception e) => switch (e) {
    NetworkException() ||
    TimeoutException() ||
    SocketException() ||
    TlsException() ||
    http.ClientException() ||
    async.TimeoutException() => UploadStopCause.noNetwork,
    ForbiddenException() ||
    UploadAddressRefused() => UploadStopCause.projectRefused,
    _ => UploadStopCause.other,
  };

  static DateTime? _sendTimeOf(Map<String, dynamic> confirmData) =>
      switch (confirmData['uploaded_at']) {
        final String at => DateTime.tryParse(at),
        _ => null,
      };

  /// Each new automatic name is stored before it is sent, so a lost answer is
  /// still found as this device's own recording.
  Future<({String id, List<ReviewFlag>? flags, LocalRecording sent})?>
  _createOnServer(
    LocalRecording recording,
    Map<String, dynamic> body,
    String sender,
    Object attempt,
  ) async {
    final namedStoryteller = body.containsKey('storyteller_id');
    LocalRecording sentAs(String? title) => recording.copyWith(
      title: Value(title),
      storytellerId: namedStoryteller && !body.containsKey('storyteller_id')
          ? const Value(null)
          : const Value.absent(),
    );
    var title = recording.title;
    for (var refusals = 1; ; refusals++) {
      body['title'] = title;
      final response = await _postCreate(recording, body, attempt, sender);
      if (response.statusCode != 409) {
        final data = decodeObject(response);
        if (response.statusCode == 200) {
          final held = ServerRecording.fromJson(data);
          if (await _recordingRepo.getRecordingByServerId(held.id) != null) {
            _log.warning('recording of ${recording.id} held by another row');
            await _recordingRepo.markAsFailed(recording.id);
            return null;
          }
          await _oweDetails(recording.id, detailsToResend(body, held), sender);
        }
        return (
          id: readString(data, 'id'),
          flags: readReviewFlagsOrNull(data),
          sent: sentAs(title),
        );
      }
      final own = await findOwnServerRecording(
        _recordingApi,
        OwnRecordingClaim(
          projectId: recording.projectId,
          title: title,
          userId: sender,
          recordedAt: recording.recordedAt,
          fileSizeBytes: recording.fileSizeBytes,
        ),
        beforeEach: () => _throwIfSenderLeft(sender),
      );
      _throwIfSenderLeft(sender);
      await _throwIfStoppedKeeping(recording.id, attempt, sender, own?.id);
      if (own != null &&
          await _recordingRepo.getRecordingByServerId(own.id) == null) {
        await _oweDetails(recording.id, detailsToChange(body, own), sender);
        return (id: own.id, flags: own.reviewFlags, sent: sentAs(title));
      }
      final automatic = recording.automaticTitle;
      if (automatic == null) {
        _log.warning('title conflict for ${recording.id}');
        await _markPermanentlyFailed(recording.id, status: 'failed_conflict');
        return null;
      }
      final renamed = recordingTitleWithSeconds(
        automatic,
        title == automatic ? recording.recordedAt : _now(),
      );
      if (refusals == _automaticTitleRefusals ||
          !await _recordingRepo.renameAutomaticTitle(recording.id, renamed)) {
        _log.warning('automatic title not resent for ${recording.id}');
        await _recordingRepo.markAsFailed(recording.id);
        return null;
      }
      title = renamed;
    }
  }

  Future<void> _throwIfStoppedKeeping(
    String id,
    Object attempt,
    String sender,
    String? serverId,
  ) async {
    if (identical(_attempts[id], attempt)) return;
    if (serverId != null) {
      await _keepAbandoned((
        localId: id,
        serverId: serverId,
        body: null,
        userId: sender,
        at: _now(),
      ));
    }
    throw const _UploadStopped();
  }

  Future<void> _keepAbandonedCreate(
    String localId,
    String sender,
    http.Response response,
  ) async {
    if (response.statusCode != 200 && response.statusCode != 201) return;
    final String serverId;
    try {
      serverId = readString(decodeObject(response), 'id');
    } on FormatException {
      return;
    } on AppException {
      return;
    }
    await _keepAbandoned((
      localId: localId,
      serverId: serverId,
      body: null,
      userId: sender,
      at: _now(),
    ));
  }

  Future<String?> _askForAbandonedId(AbandonedCreate abandoned) async {
    try {
      final answer = decodeObject(
        await guard(
          () => _client
              .post('/api/oc/recordings', body: abandoned.body!)
              .timeout(_apiTimeout),
        ),
      );
      return readString(answer, 'id');
    } on AppException catch (e) {
      _log.info('abandoned create ${abandoned.localId} asked again later', e);
      return null;
    }
  }

  Future<void> _removeAbandonedCreates() async {
    final sender = _signedInUserId();
    if (sender == null) return;
    await _saving;
    for (final abandoned in await _abandonedCreates.all()) {
      if (_now().difference(abandoned.at) < _undoWindow) continue;
      if (abandoned.userId != null && abandoned.userId != sender) continue;
      final row = await _recordingRepo.getRecordingById(abandoned.localId);
      if (row != null) {
        if (row.serverId != null &&
            (abandoned.serverId == null ||
                row.serverId == abandoned.serverId)) {
          await _abandonedCreates.remove(abandoned.localId);
        }
        continue;
      }
      final serverId =
          abandoned.serverId ?? await _askForAbandonedId(abandoned);
      if (serverId == null) continue;
      if (await _recordingRepo.getRecordingByServerId(serverId) != null) {
        await _abandonedCreates.remove(abandoned.localId);
        continue;
      }
      try {
        final held = await guard(() => _recordingApi.getRecording(serverId));
        if (held.gcsUrl == null) {
          if (held.userId != sender) continue;
          await guard(() => _recordingApi.deleteRecording(serverId));
        }
        await _abandonedCreates.remove(abandoned.localId);
      } on ValidationException catch (e) {
        if (e.statusCode == 404) {
          await _abandonedCreates.remove(abandoned.localId);
        }
      } on AppException catch (e) {
        _log.info('abandoned create $serverId stays for a later round', e);
      }
    }
  }

  Future<bool> _audioOwed(String id) async {
    final row = await _recordingRepo.getRecordingById(id);
    return row != null && owesAudio(row);
  }

  Future<void> _oweDetails(
    String id,
    Set<PendingMetadataField> owed,
    String sender,
  ) async {
    await _recordingRepo.markMetadataPending(id, owed, editedBy: sender);
    _createLeftEditsOwed |= owed.isNotEmpty;
  }

  Future<http.Response> _postCreate(
    LocalRecording recording,
    Map<String, dynamic> body,
    Object attempt,
    String sender,
  ) async {
    Future<http.Response> post() async {
      _throwIfStopped(recording.id, attempt);
      _throwIfSenderLeft(sender);
      final http.Response response;
      _onWire[recording.id] = (
        body: {...body}..remove('title'),
        sender: sender,
      );
      try {
        response = await _client
            .post('/api/oc/recordings', body: body)
            .timeout(_apiTimeout);
      } catch (_) {
        _throwIfStopped(recording.id, attempt);
        rethrow;
      } finally {
        _onWire.remove(recording.id);
      }
      if (!identical(_attempts[recording.id], attempt)) {
        await _keepAbandonedCreate(recording.id, sender, response);
        throw const _UploadStopped();
      }
      return response;
    }

    final response = await post();
    final storytellerId = body['storyteller_id'];
    if (response.statusCode != 404 ||
        storytellerId is! String ||
        await _projectHasStoryteller(
          recording.projectId,
          storytellerId,
          sender,
        )) {
      return response;
    }
    await _recordingRepo.dropStoryteller(recording.id, {
      storytellerId,
      ?recording.storytellerId,
    });
    body.remove('storyteller_id');
    return post();
  }

  Future<bool> _projectHasStoryteller(
    String projectId,
    String id,
    String sender,
  ) async {
    _throwIfSenderLeft(sender);
    try {
      final response = await _client
          .get('/api/oc/projects/$projectId/storytellers')
          .timeout(_apiTimeout);
      final ids = [
        for (final item in decodeList(response))
          switch (item) {
            {'id': final String id} => id,
            _ => throw const ParseException(field: 'id', expected: 'String'),
          },
      ];
      return ids.contains(id);
    } on AppException catch (e) {
      if (e is UnauthorizedException || e.retryable) rethrow;
      throw _StorytellerListUnread(e);
    } on FormatException catch (e) {
      throw _StorytellerListUnread(e);
    }
  }

  Value<String> _storedFlags(List<ReviewFlag>? flags) =>
      flags == null ? const Value.absent() : Value(encodeReviewFlags(flags));

  Future<void> _putBack(LocalRecording queued) =>
      _recordingRepo.updateRecording(
        queued.id,
        LocalRecordingsCompanion(
          uploadStatus: Value(queued.uploadStatus),
          retryCount: Value(queued.retryCount),
          lastRetryAt: Value(queued.lastRetryAt),
        ),
      );

  Future<bool> _processPendingStorytellers() async {
    final userId = _signedInUserId();
    if (userId == null) return false;
    var anySent = false;
    final pending = await _storytellerRepo.getPendingSyncs();
    for (final row in pending.where((r) => r.createdByUserId == userId)) {
      if (_isWithinBackoffWindow(row.retryCount, row.lastRetryAt)) continue;

      final stillOnline = await _connectivity.isOnline;
      if (!stillOnline || _signedInUserId() != userId) return anySent;

      switch (await _sendStoryteller(row)) {
        case _StorytellerSend.sent:
          anySent = true;
        case _StorytellerSend.noSession:
          return anySent;
        case _StorytellerSend.waiting:
      }
    }
    return anySent;
  }

  @override
  Future<String?> sendStoryteller(String id) async {
    final row = await _storytellerRepo.getRowById(id);
    final waits =
        row != null &&
        row.serverId == null &&
        row.createdByUserId == _signedInUserId();
    if (waits && await _connectivity.isOnline) await _sendStoryteller(row);
    return _storytellerRepo.sendableId(id);
  }

  Future<_StorytellerSend> _sendStoryteller(LocalStoryteller row) =>
      _storytellerSends[row.id] ??= _postStoryteller(row).whenComplete(() {
        _storytellerSends.remove(row.id);
      });

  Future<_StorytellerSend> _postStoryteller(LocalStoryteller row) async {
    try {
      if (!await _storytellerRepo.markUploading(row.id)) {
        return await _storytellerRepo.sendableId(row.id) == null
            ? _StorytellerSend.waiting
            : _StorytellerSend.sent;
      }
      final current = await _storytellerRepo.getRowById(row.id);
      if (current == null) return _StorytellerSend.waiting;

      final body = _storytellerBody(current);
      final response = await _client
          .post(
            '/api/oc/projects/${current.projectId}/storytellers',
            body: body,
          )
          .timeout(_apiTimeout);

      if (response.statusCode == 401) {
        _log.info('storytellers wait for a session');
        await _storytellerRepo.putBack(row);
        return _StorytellerSend.noSession;
      }
      if (response.statusCode != 201 && response.statusCode != 200) {
        _log.warning(
          'storyteller ${row.id} failed '
          'with ${response.statusCode}: ${response.body}',
        );
        _keepRefusal(current, response.statusCode);
        await _storytellerRepo.markFailed(row.id);
        return _StorytellerSend.waiting;
      }

      final data = decodeObject(response);
      final serverId = readString(data, 'id');
      final differing = storytellerFieldsDiffering(body, data);
      if (differing.isNotEmpty) {
        final edit = await _client
            .patch('/api/oc/storytellers/$serverId', body: differing)
            .timeout(_apiTimeout);
        if (edit.statusCode == 401) {
          await _storytellerRepo.putBack(row);
          return _StorytellerSend.noSession;
        }
        if (edit.statusCode != 200) {
          _log.warning('storyteller ${row.id} edit failed: ${edit.body}');
          _keepRefusal(current, edit.statusCode);
          await _storytellerRepo.markFailed(row.id);
          return _StorytellerSend.waiting;
        }
      }
      await _storytellerRepo.markUploaded(row.id, serverId);
      await _recordingRepo.reassignStorytellerId(
        fromId: row.id,
        toId: serverId,
      );
      return _StorytellerSend.sent;
    } on async.TimeoutException catch (e) {
      _log.warning('timeout syncing storyteller ${row.id}', e);
      await _storytellerRepo.markFailed(row.id);
    } on SocketException catch (e) {
      _log.warning('socket error syncing storyteller ${row.id}', e);
      await _storytellerRepo.markFailed(row.id);
    } on Exception catch (e) {
      _log.warning('error syncing storyteller ${row.id}', e);
      await _storytellerRepo.markFailed(row.id);
    }
    return _StorytellerSend.waiting;
  }

  Map<String, dynamic> _storytellerBody(LocalStoryteller row) => {
    'client_key': row.id,
    'name': row.name,
    'sex': row.sex,
    'external_acceptance_confirmed': row.externalAcceptanceConfirmed,
    if (row.age != null) 'age': row.age,
    if (row.location != null && row.location!.isNotEmpty)
      'location': row.location,
    if (row.dialect != null && row.dialect!.isNotEmpty) 'dialect': row.dialect,
  };

  void _keepRefusal(LocalStoryteller sent, int status) {
    if (status < 400 || status >= 500 || status == 408 || status == 429) return;
    _refusedStorytellers[sent.id] = (
      body: jsonEncode(_storytellerBody(sent)),
      at: _now(),
    );
  }

  /// The same storyteller would be refused again, and on Android each try
  /// raises the notification: the passes the app starts by itself wait longer.
  /// An edited storyteller, or a pass started by anything else, does not.
  bool _wasJustRefused(LocalStoryteller row) {
    final refused = _refusedStorytellers[row.id];
    return refused != null &&
        _now().difference(refused.at).abs() < _refusedStorytellerWait &&
        refused.body == jsonEncode(_storytellerBody(row));
  }

  @override
  Future<void> processPendingMetadata() async {
    // Takes the same bail-if-busy guard as [processQueue], which already drains
    // this queue: whichever runs first wins, so the two can never both be
    // pushing the same row.
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      if (!await _connectivity.isOnline) return;
      await _owedRemovals.run();
      await _processPendingMetadata(
        audioAllowed: false,
        deleteAfterUpload: false,
      );
    } finally {
      _isProcessing = false;
    }
  }

  /// First queue of the pass (ENG-403): metadata edits made while the server
  /// was out of reach.
  ///
  /// Same shape as [_processPendingStorytellers] on purpose — selection by
  /// predicate, the shared [_isWithinBackoffWindow], and no schedule of its own:
  /// the reconnect hook that already calls `processQueue` is what makes an
  /// offline edit go up by itself.
  Future<void> _processPendingMetadata({
    required bool audioAllowed,
    required bool deleteAfterUpload,
  }) async {
    final userId = _signedInUserId();
    final pending = await _recordingRepo.getPendingMetadataSyncsOf(userId);
    for (final row in pending) {
      if (_isWithinBackoffWindow(
        row.metadataRetryCount,
        row.metadataLastRetryAt,
      )) {
        continue;
      }

      final stillOnline = await _connectivity.isOnline;
      if (!stillOnline || _signedInUserId() != userId) return;

      if (await _pushPendingMetadata(
        row,
        audioAllowed: audioAllowed,
        deleteAfterUpload: deleteAfterUpload,
      )) {
        return;
      }
    }
  }

  /// Sends one row's owed fields. Returns true when the metadata queue must
  /// give up for this pass; the rest of [processQueue] carries on regardless.
  Future<bool> _pushPendingMetadata(
    LocalRecording row, {
    required bool audioAllowed,
    required bool deleteAfterUpload,
  }) async {
    try {
      final sent = await _recordingRepo.sendingMetadataOf(
        row.id,
        () => _sendOwedFields(row.id, audioAllowed: audioAllowed),
      );
      if (sent != null && sent.fields.contains(PendingMetadataField.audio)) {
        await _sendOwedAudio(sent.row, deleteAfterUpload: deleteAfterUpload);
      }
    } on ForbiddenException catch (e) {
      // Insisting cannot grant permission, and offering a retry would advertise
      // a way out that leads nowhere.
      _log.warning('metadata refused for ${row.id}', e);
      await _recordingRepo.markMetadataSyncTerminal(
        row.id,
        status: MetadataSyncStatus.failedForbidden,
      );
    } on ConflictException catch (e) {
      // The backend deduplicates on (project_id, title), and PATCH 409s on a
      // clash the same way create does. Terminal under the upload queue's own
      // name for it, because it has the same exit: renaming re-marks the row
      // pending with a fresh budget.
      _log.warning('metadata title conflict for ${row.id}', e);
      await _recordingRepo.markMetadataSyncTerminal(
        row.id,
        status: MetadataSyncStatus.failedConflict,
      );
    } on UnauthorizedException catch (e) {
      // The session, not the edit. The token can still refresh, and every other
      // row in this queue would hit the same wall — so give up on the metadata
      // queue for this pass and charge the edit nothing. Spending a retry here
      // would burn the budget of an edit that was never refused.
      //
      // It ends this queue only. `processQueue` carries on to the Wi-Fi gate,
      // the storyteller drain and the uploads, which meet the same 401 and
      // leave each recording pending without spending a retry (ENG-3300).
      _log.info('metadata queue paused, session not accepted', e);
      return true;
    } on AppException catch (e, st) {
      if (e.retryable) {
        _log.warning('retryable metadata failure for ${row.id}', e);
        await _recordingRepo.markMetadataSyncFailed(row.id);
      } else {
        _log.warning('permanent metadata failure for ${row.id}', e, st);
        await _recordingRepo.markMetadataSyncTerminal(
          row.id,
          status: MetadataSyncStatus.failedExhausted,
        );
      }
    } on Exception catch (e, st) {
      // Transport faults and other transient Exception subtypes → retry.
      // `Error` subtypes are deliberately not caught; they propagate as bugs.
      _log.warning('unexpected error syncing metadata for ${row.id}', e, st);
      await _recordingRepo.markMetadataSyncFailed(row.id);
    }
    return false;
  }

  Future<({LocalRecording row, Set<PendingMetadataField> fields})?>
  _sendOwedFields(String id, {required bool audioAllowed}) async {
    final row = await _recordingRepo.getRecordingById(id);
    if (row == null ||
        row.metadataSyncStatus != MetadataSyncStatus.pending ||
        !audioAllowed && owesAudio(row)) {
      return null;
    }
    final owed = decodePendingMetadataFields(row.pendingMetadataJson);
    if (owed.isEmpty) {
      // Queued but owing nothing: a row written by a build whose field names
      // this one does not know. Clearing it beats reselecting it every pass.
      await _recordingRepo.clearPendingMetadataFields(
        row.id,
        PendingMetadataField.values.toSet(),
      );
      return null;
    }

    final (row: sendRow, :fields) = await readyToSend(
      row,
      owed,
      _storytellerRepo,
    );
    if (fields.isEmpty) return null;

    final outcome = await _recordingApi
        .updateRecording(
          row.serverId!,
          buildPendingMetadataRequest(sendRow, fields),
        )
        .timeout(_apiTimeout);
    if (!outcome.success) {
      await _recordingRepo.markMetadataSyncFailed(row.id);
      return null;
    }
    // Compare-and-clear against the row the request was built from: an edit
    // that landed while the PATCH was in flight must stay owed, or the server
    // keeps the older value and the device the newer one with nothing left to
    // reconcile them.
    final settled = fields.difference({PendingMetadataField.audio});
    await _recordingRepo.clearPushedMetadataFields(row.id, settled, row);
    final flags = outcome.reviewFlags;
    if (flags != null) {
      await _recordingRepo.updateReviewFlags(row.id, flags);
    }
    return (row: row, fields: fields);
  }

  Future<void> _sendOwedAudio(
    LocalRecording sent, {
    required bool deleteAfterUpload,
  }) async {
    final row = await _recordingRepo.getRecordingById(sent.id);
    if (row == null) return;
    if ((row.durationSeconds, row.fileSizeBytes) !=
        (sent.durationSeconds, sent.fileSizeBytes)) {
      return;
    }
    final outcome = await _uploadRecording(
      row,
      senderOf: (_) => sent.metadataEditedByUserId,
      deleteAfterUpload: deleteAfterUpload,
    );
    if (outcome == _UploadOutcome.uploaded) {
      await _recordingRepo.clearPushedMetadataFields(sent.id, {
        PendingMetadataField.audio,
      }, sent);
      return;
    }
    final after = await _recordingRepo.getRecordingById(sent.id);
    if (after == null || after.uploadStatus == row.uploadStatus) return;
    await _putBack(row);
    if (after.localFilePath != row.localFilePath) return;
    if (after.uploadStatus == 'failed') {
      await _recordingRepo.markMetadataSyncFailed(sent.id);
    } else {
      await _recordingRepo.markMetadataSyncTerminal(
        sent.id,
        status: MetadataSyncStatus.failedExhausted,
      );
    }
  }

  Future<String?> _withoutLostTemporaryStoryteller(
    LocalRecording recording,
  ) async {
    final storytellerId = recording.storytellerId;
    if (storytellerId == null ||
        !storytellerId.startsWith(localStorytellerIdPrefix) ||
        await _storytellerRepo.getRowById(storytellerId) != null) {
      return storytellerId;
    }
    await _recordingRepo.setStoryteller(recording.id, storytellerId: null);
    return null;
  }

  Future<String?> _resolveStorytellerServerId(String referencedId) async {
    final row = await _storytellerRepo.getRowById(referencedId);
    if (row == null) {
      return referencedId;
    }
    if (row.serverId != null && row.serverId!.isNotEmpty) {
      return row.serverId;
    }
    if (row.syncStatus == 'synced') {
      return row.id;
    }
    return null;
  }

  /// Adds the create-call fields the API treats as optional. Absent and empty
  /// are both omitted, so an empty local string never becomes a foreign key.
  void _addOptionalCreateFields(
    Map<String, dynamic> body,
    LocalRecording recording,
  ) {
    void put(String key, String? value) {
      if (value != null && value.isNotEmpty) body[key] = value;
    }

    put('register_id', recording.registerId);
    put('secondary_genre_id', recording.secondaryGenreId);
    put('secondary_subcategory_id', recording.secondarySubcategoryId);
    put('secondary_register_id', recording.secondaryRegisterId);
    if ((
          recording.splitFromId,
          recording.splitIndex,
          recording.splitSegmentCount,
        )
        case (final from?, final index?, final count?)) {
      body['split_from_id'] = from;
      body['split_index'] = index;
      body['split_segment_count'] = count;
    }
  }

  /// Writes a status the drain does not pick up, with the retry budget spent
  /// to match. Every such status is its own — the generic `failed` is
  /// reserved for a row that still has attempts left — so the detail screen can
  /// name what happened and offer the way out. The budget path does not come
  /// through here: [LocalRecordingRepository.markAsFailed] owns it, because it
  /// is the one that reads the count.
  Future<void> _markPermanentlyFailed(
    String id, {
    String status = 'failed_exhausted',
    UploadStopCause? cause,
  }) async {
    await _recordingRepo.updateRecording(
      id,
      LocalRecordingsCompanion(
        uploadStatus: Value(status),
        uploadStopCause: Value(cause?.stored),
        retryCount: const Value(kMaxUploadRetries),
        lastRetryAt: Value(DateTime.now()),
      ),
    );
  }
}
