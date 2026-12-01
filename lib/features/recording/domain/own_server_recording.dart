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

bool isOwnServerRecording(ServerRecording server, OwnRecordingClaim claim) =>
    claim.title != null &&
    claim.userId != null &&
    server.projectId == claim.projectId &&
    server.title == claim.title &&
    server.userId == claim.userId &&
    _wholeSeconds(server.recordedAt) == _wholeSeconds(claim.recordedAt) &&
    server.fileSizeBytes == claim.fileSizeBytes &&
    server.gcsUrl == null;

// The device stores the instant to the second, so finer digits the server kept
// from a first attempt would make the same recording look like another.
int _wholeSeconds(DateTime at) => at.millisecondsSinceEpoch ~/ 1000;

/// Null on any doubt: a recording is never taken over on a failed lookup.
Future<ServerRecording?> findOwnServerRecording(
  RecordingApiRepository api,
  OwnRecordingClaim claim,
) async {
  try {
    final holders = await api
        .listRecordings(claim.projectId, title: claim.title, limit: 1)
        .timeout(_lookupTimeout);
    return holders.where((r) => isOwnServerRecording(r, claim)).firstOrNull;
  } catch (_) {
    return null;
  }
}
