import 'package:drift/drift.dart' show Value;
import 'package:http/http.dart' as http;

import '../../../../core/config/url_policy.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart'
    show AppException, ConflictException;
import '../../../../core/network/authenticated_client.dart';
import '../../../../core/network/error_boundary.dart'
    show guard, throwForResponse;
import '../../../../core/network/response_decoder.dart';
import '../../../../core/platform/file_source.dart';
import '../../../../core/serialization/safe_read.dart';
import '../../../../core/util/crc32c.dart';
import '../../../../core/util/crc32c_async.dart';
import '../../../sync/data/services/resumable_upload_service.dart';
import '../../domain/entities/pending_metadata_field.dart';
import '../../domain/entities/update_recording_request.dart';
import '../../domain/own_server_recording.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../repositories/local_recording_repository.dart';

const int _smallFileThreshold = 5 * 1024 * 1024;

/// `code` carried by the [ConflictException] the **create** call raises.
const kDuplicateRecordingTitleCode = 'recording_title_taken';

/// Whether [error] is the one conflict a rename can actually fix.
///
/// The backend deduplicates `POST /api/oc/recordings` on `(project_id, title)`,
/// so a 409 there is a name clash the user can resolve. A 409 from upload-url
/// or confirm-upload is not: the bytes may already be in GCS and the recording
/// already registered, so offering a rename would advertise an exit that leads
/// nowhere. `SyncEngine` makes the same discrimination at the same call site —
/// see [/lib/features/sync/docs.md].
bool isDuplicateRecordingTitle(Object error) =>
    error is ConflictException && error.code == kDuplicateRecordingTitleCode;

String webShadowRecordingId(String serverId) => 'web_$serverId';

abstract interface class WebSendsHolder {
  void hold(String id);
  void release(String id);
}

class DirectUploadMetadata {
  const DirectUploadMetadata({
    required this.projectId,
    required this.genreId,
    required this.subcategoryId,
    this.registerId,
    this.storytellerId,
    this.userId,
    this.title,
    this.description,
    required this.durationSeconds,
    required this.fileSizeBytes,
    required this.format,
    required this.recordedAt,
  });

  final String projectId;
  final String genreId;
  final String subcategoryId;
  final String? registerId;
  final String? storytellerId;
  final String? userId;
  final String? title;
  final String? description;
  final double durationSeconds;
  final int fileSizeBytes;
  final String format;
  final DateTime recordedAt;
}

class DirectRecordingUploader {
  DirectRecordingUploader({
    required AuthenticatedClient client,
    required RecordingApiRepository recordingApi,
    required ResumableUploadService resumableUploadService,
    required LocalRecordingRepository recordingRepo,
    required WebSendsHolder busy,
  }) : _client = client,
       _busy = busy,
       _recordingApi = recordingApi,
       _resumableUploadService = resumableUploadService,
       _recordingRepo = recordingRepo;

  final AuthenticatedClient _client;
  final RecordingApiRepository _recordingApi;
  final ResumableUploadService _resumableUploadService;
  final LocalRecordingRepository _recordingRepo;
  final WebSendsHolder _busy;

  static const Duration _apiTimeout = Duration(seconds: 30);

  Future<String> upload({
    required FileSource source,
    required DirectUploadMetadata meta,
    void Function(int sent, int total)? onProgress,
    void Function()? onDetailsNotSaved,
  }) async {
    final (id: serverId, :change) = await _createMetadata(meta);
    final shadowId = webShadowRecordingId(serverId);
    _busy.hold(shadowId);
    var sent = false;
    try {
      await _keepShadow(serverId, source, meta);
      if (source.length < _smallFileThreshold) {
        await _uploadSingleShot(
          serverId: serverId,
          source: source,
          meta: meta,
          onProgress: onProgress,
        );
      } else {
        await _uploadResumable(
          serverId: serverId,
          source: source,
          meta: meta,
          onProgress: onProgress,
        );
      }
      await _recordingRepo.deleteRecording(shadowId);
      sent = true;
    } finally {
      if (!sent) _busy.release(shadowId);
    }
    if (change != null) {
      await _sendDetails(serverId, change, onDetailsNotSaved);
    }

    return serverId;
  }

  Future<void> _sendDetails(
    String serverId,
    UpdateRecordingRequest change,
    void Function()? onDetailsNotSaved,
  ) async {
    try {
      final outcome = await guard(
        () => _recordingApi
            .updateRecording(serverId, change)
            .timeout(_apiTimeout),
      );
      if (!outcome.success) onDetailsNotSaved?.call();
    } on AppException {
      onDetailsNotSaved?.call();
    }
  }

  UpdateRecordingRequest? _changeOf(
    Map<String, dynamic> sent,
    Set<PendingMetadataField> owed,
  ) {
    if (owed.isEmpty) return null;
    String? owedValue(PendingMetadataField field, String key) =>
        owed.contains(field) ? sent[key] as String? : null;
    return UpdateRecordingRequest(
      description: owedValue(PendingMetadataField.description, 'description'),
      genreId: owedValue(PendingMetadataField.genre, 'genre_id'),
      subcategoryId: owedValue(
        PendingMetadataField.subcategory,
        'subcategory_id',
      ),
      registerId: owedValue(PendingMetadataField.register, 'register_id'),
      clearSecondary: owed.contains(PendingMetadataField.secondary),
      storytellerId: owed.contains(PendingMetadataField.storyteller)
          ? owedValue(PendingMetadataField.storyteller, 'storyteller_id') ?? ''
          : null,
    );
  }

  Future<({String id, UpdateRecordingRequest? change})> _createMetadata(
    DirectUploadMetadata meta,
  ) async {
    final createBody = <String, dynamic>{
      'project_id': meta.projectId,
      'genre_id': meta.genreId,
      'subcategory_id': meta.subcategoryId,
      'title': meta.title,
      'description': meta.description,
      'duration_seconds': meta.durationSeconds,
      'file_size_bytes': meta.fileSizeBytes,
      'format': meta.format,
      'recorded_at': meta.recordedAt.toUtc().toIso8601String(),
    };
    if (meta.registerId != null && meta.registerId!.isNotEmpty) {
      createBody['register_id'] = meta.registerId;
    }
    if (meta.storytellerId != null && meta.storytellerId!.isNotEmpty) {
      createBody['storyteller_id'] = meta.storytellerId;
    }

    final createResponse = await _client
        .post('/api/oc/recordings', body: createBody)
        .timeout(_apiTimeout);
    // Tagged inline at this one call site, like SyncEngine: only the create
    // call dedupes on (project_id, title), so only its 409 is a taken title.
    if (createResponse.statusCode == 409) {
      final own = await findOwnServerRecording(
        _recordingApi,
        OwnRecordingClaim(
          projectId: meta.projectId,
          title: meta.title,
          userId: meta.userId,
          recordedAt: meta.recordedAt,
          fileSizeBytes: meta.fileSizeBytes,
        ),
      );
      if (own == null) {
        throw const ConflictException(code: kDuplicateRecordingTitleCode);
      }
      return (
        id: own.id,
        change: _changeOf(createBody, detailsToChange(createBody, own)),
      );
    }
    // Shared status table: 4xx (validation 422) -> non-retryable typed
    // failure, 5xx -> retryable ServerException.
    if (createResponse.statusCode != 201) {
      throwForResponse(createResponse);
    }
    final createData = decodeObject(createResponse);
    return (id: readString(createData, 'id'), change: null);
  }

  Future<void> _uploadSingleShot({
    required String serverId,
    required FileSource source,
    required DirectUploadMetadata meta,
    void Function(int sent, int total)? onProgress,
  }) async {
    final bytes = await source.readRange(0, source.length);
    final clientCrc = await crc32cBytesBase64(bytes);

    final urlResponse = await _client
        .post(
          '/api/oc/recordings/upload-url',
          body: {'recording_id': serverId, 'format': meta.format},
        )
        .timeout(_apiTimeout);
    if (urlResponse.statusCode != 200) {
      throwForResponse(urlResponse);
    }
    final urlData = decodeObject(urlResponse);
    final uploadUrl = readString(urlData, 'upload_url');
    if (!isHttpsUrl(uploadUrl)) {
      throw _UploaderException('Insecure upload URL (non-https)');
    }
    final contentType =
        readStringOrNull(urlData, 'content_type') ?? 'application/octet-stream';

    final putRequest = http.Request('PUT', Uri.parse(uploadUrl));
    putRequest.headers['Content-Type'] = contentType;
    putRequest.bodyBytes = bytes;
    final uploadTimeout = Duration(
      seconds: 120 + (bytes.length ~/ (10 * 1024 * 1024)) * 60,
    );
    final putStreamed = await _client.rawClient
        .send(putRequest)
        .timeout(uploadTimeout);
    final putBody = await putStreamed.stream.bytesToString();
    if (putStreamed.statusCode != 200) {
      throw _UploaderException(
        'GCS PUT failed (${putStreamed.statusCode}): $putBody',
      );
    }

    final gcsCrc = parseGcsCrc32cHeader(putStreamed.headers);
    if (gcsCrc != null && gcsCrc != clientCrc) {
      throw _UploaderException(
        'CRC32C mismatch (client=$clientCrc, gcs=$gcsCrc)',
      );
    }

    await _recordingRepo.updateRecording(
      webShadowRecordingId(serverId),
      LocalRecordingsCompanion(uploadedBytes: Value(bytes.length)),
    );
    onProgress?.call(bytes.length, bytes.length);
    await confirm(serverId, crc32c: clientCrc);
  }

  Future<void> _keepShadow(
    String serverId,
    FileSource source,
    DirectUploadMetadata meta,
  ) async {
    // Where the bytes can be read back from if this upload is cut short. On
    // native that is the file itself; on web the key capture wrote them under.
    // Empty when the source has neither — a file the browser handed over from
    // a picker dies with the page, and the row saying so is what lets a resume
    // tell "I still have the audio" from "I have to ask for it again". A made
    // up path would look like the first and behave like the second (ENG-427).
    final storedAt = source.filePath ?? source.storageKey ?? '';

    await _recordingRepo.upsertRecording(
      LocalRecordingsCompanion(
        id: Value(webShadowRecordingId(serverId)),
        projectId: Value(meta.projectId),
        genreId: Value(meta.genreId),
        subcategoryId: meta.subcategoryId.isNotEmpty
            ? Value(meta.subcategoryId)
            : const Value.absent(),
        registerId: meta.registerId != null && meta.registerId!.isNotEmpty
            ? Value(meta.registerId)
            : const Value.absent(),
        storytellerId:
            meta.storytellerId != null && meta.storytellerId!.isNotEmpty
            ? Value(meta.storytellerId)
            : const Value.absent(),
        userId: meta.userId != null ? Value(meta.userId) : const Value.absent(),
        title: meta.title != null ? Value(meta.title) : const Value.absent(),
        description: meta.description != null
            ? Value(meta.description)
            : const Value.absent(),
        durationSeconds: Value(meta.durationSeconds),
        fileSizeBytes: Value(meta.fileSizeBytes),
        format: Value(meta.format),
        localFilePath: Value(storedAt),
        serverId: Value(serverId),
        uploadStatus: const Value('web_uploading'),
        recordedAt: Value(meta.recordedAt),
      ),
    );
  }

  Future<void> _uploadResumable({
    required String serverId,
    required FileSource source,
    required DirectUploadMetadata meta,
    void Function(int sent, int total)? onProgress,
  }) async {
    final result = await _resumableUploadService.uploadFromSource(
      recordingId: webShadowRecordingId(serverId),
      serverId: serverId,
      source: source,
      format: meta.format,
      onProgress: onProgress,
    );
    if (!result.success) {
      if (result.failedForNetwork) throw result.failure;
      throw _UploaderException(
        'Resumable upload failed: ${result.error ?? 'unknown'}',
      );
    }

    await confirm(serverId, crc32c: result.clientCrc32c);
  }

  Future<void> confirm(String serverId, {required String? crc32c}) async {
    final confirmBody = <String, dynamic>{};
    if (crc32c != null) confirmBody['crc32c'] = crc32c;

    final confirmResponse = await _client
        .post('/api/oc/recordings/$serverId/confirm-upload', body: confirmBody)
        .timeout(_apiTimeout);
    if (confirmResponse.statusCode != 200) {
      throwForResponse(confirmResponse);
    }
  }
}

class _UploaderException implements Exception {
  _UploaderException(this.message);
  final String message;
  @override
  String toString() => message;
}
