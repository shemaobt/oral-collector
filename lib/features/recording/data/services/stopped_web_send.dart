import '../../../../core/database/app_database.dart' show LocalRecording;
import '../../../../core/errors/app_exception.dart' show AppException;
import '../../../../core/network/error_boundary.dart' show guard;
import '../../domain/repositories/recording_api_repository.dart';
import '../repositories/local_recording_repository.dart';

Future<bool> discardStoppedWebSends(
  RecordingApiRepository api,
  LocalRecordingRepository rows,
  List<LocalRecording> sends,
) async {
  for (final send in sends) {
    final serverId = send.serverId;
    if (serverId != null) {
      try {
        await guard(() => api.deleteRecording(serverId));
      } on AppException {
        return false;
      }
    }
    await rows.deleteRecording(send.id);
  }
  return true;
}
