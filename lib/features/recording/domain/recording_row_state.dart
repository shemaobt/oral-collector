import 'entities/classification.dart';
import 'entities/local_recording_entity.dart';
import 'entities/review_pendency.dart';
import 'upload_refusal.dart';

enum RecordingRowState { needsYou, sending, paused, incomplete, onDevice, sent }

const _sendingStatuses = {'uploading', 'web_uploading'};
const _sentStatuses = {'uploaded', 'verified'};

RecordingRowState recordingRowState(
  LocalRecordingEntity recording, {
  required bool recordingActive,
  int? sendingPercent,
}) {
  final status = recording.uploadStatus;
  if (stoppedUploadStatuses.contains(status) || _collides(recording)) {
    return RecordingRowState.needsYou;
  }
  final inFlight = sendingPercent != null || _sendingStatuses.contains(status);
  final begun = status == 'local' && recording.serverId != null;
  final pausable = status != 'web_uploading' && (inFlight || begun);
  if (recordingActive && pausable) return RecordingRowState.paused;
  if (inFlight) return RecordingRowState.sending;
  if (recordingPendencies(recording).isNotEmpty) {
    return RecordingRowState.incomplete;
  }
  return _sentStatuses.contains(status)
      ? RecordingRowState.sent
      : RecordingRowState.onDevice;
}

bool _collides(LocalRecordingEntity r) => secondaryEqualsPrimary(
  primaryRegisterId: r.registerId,
  primaryGenreId: r.genreId,
  primarySubcategoryId: r.subcategoryId,
  secondaryRegisterId: r.secondaryRegisterId,
  secondaryGenreId: r.secondaryGenreId,
  secondarySubcategoryId: r.secondarySubcategoryId,
);

int sentPercent(LocalRecordingEntity r) =>
    r.fileSizeBytes <= 0 ? 0 : r.uploadedBytes * 100 ~/ r.fileSizeBytes;
