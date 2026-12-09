import 'entities/classification.dart';
import 'entities/local_recording_entity.dart';
import 'entities/pending_metadata_field.dart';
import 'entities/review_pendency.dart';
import 'upload_refusal.dart';

enum RecordingRowState { needsYou, sending, paused, incomplete, onDevice, sent }

const _sendingStatuses = {'uploading', 'web_uploading'};
const _sentStatuses = {'uploaded', 'verified'};

RecordingRowState recordingRowState(
  LocalRecordingEntity recording, {
  required bool recordingActive,
  int? sendingPercent,
  bool sendStopped = false,
}) {
  final status = recording.uploadStatus;
  if (sendStopped || recordingNeeds(recording).isNotEmpty) {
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

enum RecordingNeedAction {
  rename,
  writeDescription,
  retry,
  delete,
  removeSecondary,
  editAgain,
}

enum RecordingNeed {
  nameTaken(RecordingNeedAction.rename),
  descriptionTooShort(RecordingNeedAction.writeDescription),
  sendStopped(RecordingNeedAction.retry),
  audioRefused(RecordingNeedAction.retry),
  editedAudioRefused(RecordingNeedAction.retry),
  audioGone(RecordingNeedAction.delete),
  secondaryEqualsPrimary(RecordingNeedAction.removeSecondary),
  detailsNotSent(RecordingNeedAction.editAgain),
  detailsForbidden(RecordingNeedAction.editAgain);

  const RecordingNeed(this.action);

  final RecordingNeedAction action;
}

bool _descriptionBlank(LocalRecordingEntity r) =>
    (r.description ?? '').trim().isEmpty;

List<RecordingNeed> recordingNeeds(LocalRecordingEntity r) {
  final status = r.uploadStatus;
  final details = r.metadataSyncStatus;
  return [
    if (status == 'failed_conflict' ||
        details == MetadataSyncStatus.failedConflict)
      RecordingNeed.nameTaken,
    if (status == 'failed_description' && !_descriptionBlank(r))
      RecordingNeed.descriptionTooShort,
    if (status == 'failed_exhausted') RecordingNeed.sendStopped,
    if (isRefusalStatus(status))
      r.gcsUrl == null
          ? RecordingNeed.audioRefused
          : RecordingNeed.editedAudioRefused,
    if (status == 'failed_missing_file') RecordingNeed.audioGone,
    if (_collides(r)) RecordingNeed.secondaryEqualsPrimary,
    if (details == MetadataSyncStatus.failedExhausted)
      RecordingNeed.detailsNotSent,
    if (details == MetadataSyncStatus.failedForbidden)
      RecordingNeed.detailsForbidden,
  ];
}

bool needActionEnabled(RecordingNeed need, {required bool canEdit}) =>
    switch (need) {
      RecordingNeed.detailsForbidden => false,
      _ when need.action == RecordingNeedAction.retry => true,
      _ => canEdit,
    };
