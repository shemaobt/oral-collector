import '../../../core/database/app_database.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/pending_metadata_field.dart';
import '../domain/server_deletion_policy.dart';
import 'local_recording_to_entity.dart';

bool shownTo(LocalRecording row, String? viewerId) =>
    (viewerId != null && row.userId == viewerId) ||
    serverHasRecording(serverId: row.serverId, uploadStatus: row.uploadStatus);

LocalRecordingEntity? entityShownTo(LocalRecording row, String? viewerId) {
  if (!shownTo(row, viewerId)) return null;
  final entity = localRecordingToEntity(row);
  if (viewerId != null && row.metadataEditedByUserId == viewerId) return entity;
  return entity.copyWith(
    metadataSyncStatus: MetadataSyncStatus.synced,
    pendingMetadataFields: const {},
  );
}
