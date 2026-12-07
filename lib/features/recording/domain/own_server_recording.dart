import '../../../core/errors/app_exception.dart';
import '../../../core/network/error_boundary.dart';
import 'entities/pending_metadata_field.dart';
import 'entities/server_recording.dart';
import 'repositories/recording_api_repository.dart';

const _lookupTimeout = Duration(seconds: 30);

class OwnRecordingClaim {
  const OwnRecordingClaim({
    required this.projectId,
    required this.title,
    required this.userId,
    required this.recordedAt,
    required this.fileSizeBytes,
  });

  final String projectId;
  final String? title;
  final String? userId;
  final DateTime recordedAt;
  final int fileSizeBytes;
}

const _unsentStatus = 'local';
const _cutShortStatuses = ['uploading', 'upload_failed'];

bool _isCutShort(ServerRecording server) =>
    _cutShortStatuses.contains(server.uploadStatus);

const _finishedStatuses = ['uploaded', 'verified'];

bool _matches(ServerRecording server, OwnRecordingClaim claim) =>
    claim.title != null &&
    claim.userId != null &&
    server.projectId == claim.projectId &&
    server.title == claim.title &&
    server.userId == claim.userId &&
    server.fileSizeBytes == claim.fileSizeBytes;

bool isOwnServerRecording(ServerRecording server, OwnRecordingClaim claim) =>
    _matches(server, claim) &&
    (_isCutShort(server) ||
        server.recordedAt.isAtSameMomentAs(claim.recordedAt)) &&
    server.gcsUrl == null;

bool isFinishedRecording(ServerRecording server) =>
    _finishedStatuses.contains(server.uploadStatus);

bool isOwnFinishedRecording(ServerRecording server, OwnRecordingClaim claim) =>
    _matches(server, claim) &&
    server.recordedAt.isAtSameMomentAs(claim.recordedAt) &&
    isFinishedRecording(server);

Set<PendingMetadataField> detailsToChange(
  Map<String, dynamic> sent,
  ServerRecording held,
) => _isCutShort(held) ? detailsDiffering(sent, held) : const {};

Set<PendingMetadataField> detailsDiffering(
  Map<String, dynamic> sent,
  ServerRecording held,
) => {
  if (sent['title'] != held.title) PendingMetadataField.title,
  if (sent['description'] != held.description) PendingMetadataField.description,
  if (sent['genre_id'] != held.genreId) PendingMetadataField.genre,
  if (sent['subcategory_id'] != held.subcategoryId)
    PendingMetadataField.subcategory,
  if (sent['register_id'] != held.registerId) PendingMetadataField.register,
  if (sent['secondary_genre_id'] != held.secondaryGenreId ||
      sent['secondary_subcategory_id'] != held.secondarySubcategoryId ||
      sent['secondary_register_id'] != held.secondaryRegisterId)
    PendingMetadataField.secondary,
  if (sent['storyteller_id'] != held.storytellerId)
    PendingMetadataField.storyteller,
};

Set<PendingMetadataField> detailsToResend(
  Map<String, dynamic> sent,
  ServerRecording held,
) => {
  ...detailsDiffering(sent, held),
  if (sent['duration_seconds'] != held.durationSeconds ||
      sent['file_size_bytes'] != held.fileSizeBytes)
    PendingMetadataField.audio,
};

Future<ServerRecording?> findOwnFinishedRecording(
  RecordingApiRepository api,
  OwnRecordingClaim claim,
) async {
  try {
    final holders = await guard(
      () => api
          .listRecordings(claim.projectId, title: claim.title, limit: 1)
          .timeout(_lookupTimeout),
    );
    return holders.where((r) => isOwnFinishedRecording(r, claim)).firstOrNull;
  } on AppException {
    return null;
  }
}

Future<ServerRecording?> findOwnSentRecording(
  RecordingApiRepository api,
  OwnRecordingClaim claim,
) async {
  for (final status in [null, _unsentStatus, ..._cutShortStatuses]) {
    final holders = await guard(
      () => api
          .listRecordings(
            claim.projectId,
            title: claim.title,
            uploadStatus: status,
            limit: 1,
          )
          .timeout(_lookupTimeout),
    );
    final own = holders
        .where(
          (r) =>
              isOwnFinishedRecording(r, claim) ||
              isOwnServerRecording(r, claim),
        )
        .firstOrNull;
    if (own != null) return own;
  }
  return null;
}

/// Null on any doubt: a recording is never taken over on a failed lookup.
Future<ServerRecording?> findOwnServerRecording(
  RecordingApiRepository api,
  OwnRecordingClaim claim,
) async {
  try {
    for (final status in [_unsentStatus, ..._cutShortStatuses]) {
      final holders = await guard(
        () => api
            .listRecordings(
              claim.projectId,
              title: claim.title,
              uploadStatus: status,
              limit: 1,
            )
            .timeout(_lookupTimeout),
      );
      if (holders.isNotEmpty) {
        return holders.where((r) => isOwnServerRecording(r, claim)).firstOrNull;
      }
    }
    return null;
  } on AppException {
    return null;
  }
}
