import '../../../../core/database/app_database.dart' show LocalRecording;
import '../../../../core/errors/app_exception.dart'
    show AppException, ValidationException;
import '../../../../core/network/error_boundary.dart' show guard;
import '../../domain/own_server_recording.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../repositories/local_recording_repository.dart';

Future<bool> discardStoppedWebSends(
  RecordingApiRepository api,
  LocalRecordingRepository rows,
  List<LocalRecording> sends, {
  Duration wait = const Duration(seconds: 30),
}) async {
  final ids = {for (final send in sends) send.id};
  final still = await rows.getPendingWebUploads();
  for (final send in still.where((r) => ids.contains(r.id))) {
    final serverId = send.serverId;
    if (serverId != null) {
      try {
        await _dropUnfinished(api, serverId, wait);
      } on AppException {
        return false;
      }
    }
    await rows.deleteRecording(send.id);
  }
  return true;
}

Future<void> _dropUnfinished(
  RecordingApiRepository api,
  String serverId,
  Duration wait,
) async {
  try {
    final held = await guard(() => api.getRecording(serverId).timeout(wait));
    if (isFinishedRecording(held)) return;
  } on ValidationException catch (e) {
    if (e.statusCode == 404) return;
    rethrow;
  }
  await guard(() => api.deleteRecording(serverId).timeout(wait));
}
