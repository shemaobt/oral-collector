import '../../../core/database/app_database.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/pending_metadata_field.dart';
import '../domain/server_deletion_policy.dart';
import 'local_recording_to_entity.dart';

bool shownTo(LocalRecording row, String? viewerId) =>
    (viewerId != null && row.userId == viewerId) || _acceptedOnce(row);

LocalRecordingEntity? entityShownTo(LocalRecording row, String? viewerId) {
  if (!shownTo(row, viewerId)) return null;
  final entity = localRecordingToEntity(row);
  if (viewerId != null && changedBy(row) == viewerId) return entity;
  return entity.copyWith(
    uploadStatus: _acceptedOnce(row) && !_settled(row) ? 'uploaded' : null,
    metadataSyncStatus: MetadataSyncStatus.synced,
    pendingMetadataFields: const {},
  );
}

String? changedBy(LocalRecording row) =>
    row.metadataEditedByUserId ?? row.userId;

bool _settled(LocalRecording row) =>
    serverHasRecording(serverId: row.serverId, uploadStatus: row.uploadStatus);

bool _acceptedOnce(LocalRecording row) =>
    _settled(row) ||
    ((row.serverId ?? '').isNotEmpty && (row.gcsUrl ?? '').isNotEmpty);
