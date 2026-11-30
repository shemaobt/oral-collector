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
  if (sendingPercent != null || _sendingStatuses.contains(status)) {
    return recordingActive
        ? RecordingRowState.paused
        : RecordingRowState.sending;
  }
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
