import '../../../core/errors/app_exception.dart';
import '../../../core/network/error_boundary.dart';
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
const _audiolessStatuses = [_unsentStatus, 'uploading', 'upload_failed'];

bool isOwnServerRecording(ServerRecording server, OwnRecordingClaim claim) =>
    claim.title != null &&
    claim.userId != null &&
    server.projectId == claim.projectId &&
    server.title == claim.title &&
    server.userId == claim.userId &&
    (server.uploadStatus != _unsentStatus ||
        server.recordedAt.isAtSameMomentAs(claim.recordedAt)) &&
    server.fileSizeBytes == claim.fileSizeBytes &&
    server.gcsUrl == null;

/// Null on any doubt: a recording is never taken over on a failed lookup.
/// A send cut after the server handed out its address leaves the recording
/// past `local`, and a file picked again may carry another instant.
Future<ServerRecording?> findOwnServerRecording(
  RecordingApiRepository api,
  OwnRecordingClaim claim,
) async {
  try {
    for (final status in _audiolessStatuses) {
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
