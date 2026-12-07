import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/pending_metadata_field.dart';
import 'notifiers/recording_detail_notifier.dart';
import 'widgets/edit_recording_details_sheet.dart';

/// The edit is on this device and the metadata outbox will resend it on
/// reconnect (ENG-403), so the message says to expect that. Under ENG-399 it
/// asked the user to redo the edit online, which is now wasted work: every
/// mutation that reports `savedLocallyOnly` has a server copy to owe, and
/// marks the fields it touched as pending in the same breath.
///
/// The one mutation that can report it without queuing is `moveCategory` on a
/// recording the server has never seen — it asks the server without checking
/// for a `serverId` first. The promise still holds there: that recording is
/// in the upload queue, and its genre and subcategory ride along on the
/// create call. (Reporting it as pending at all is an ENG-399 quirk, not a
/// lost edit.)
void showSavedOnDeviceOnly(BuildContext context) {
  showQuickNotice(
    context,
    AppLocalizations.of(context).recording_savedOnDeviceOnly,
    sign: Sign.device,
  );
}

Future<void> openEditDetails(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording, {
  bool forDescription = false,
}) async {
  final tried = <PendingMetadataField>{};
  final provider = recordingDetailProvider(detailId);
  await showEditRecordingDetailsSheet(
    context,
    initialTitle: recording.title ?? '',
    initialDescription: recording.description ?? '',
    forDescription: forDescription,
    projectId: recording.projectId,
    initialStoryteller: ref.read(provider).resolvedStoryteller,
    initialStorytellerId: recording.storytellerId,
    onSave: (details) => ref
        .read(provider.notifier)
        .saveDetails(
          recording,
          title: details.title,
          description: details.description,
          storyteller: details.storyteller,
          tried: tried,
        ),
  );
}

Future<void> clearSecondaryClassification(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording,
) async {
  final outcome = await ref
      .read(recordingDetailProvider(detailId).notifier)
      .saveSecondary(recording, null);
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  switch (outcome) {
    case RecordingMutationResult.forbidden:
      showQuickNotice(
        context,
        l10n.recording_moveNoPermission,
        tone: QuickNoticeTone.failed,
      );
    case RecordingMutationResult.savedLocallyOnly:
      showSavedOnDeviceOnly(context);
    case RecordingMutationResult.failed ||
        RecordingMutationResult.titleConflict:
      showQuickNotice(
        context,
        l10n.recording_updateFailed,
        tone: QuickNoticeTone.failed,
      );
    case RecordingMutationResult.success:
      showQuickNotice(context, l10n.recording_secondaryRemoved);
  }
}

Future<void> retryUpload(
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording,
) async {
  await ref.read(syncNotifierProvider.notifier).resetAndRetry(recording.id);
  await ref.read(recordingDetailProvider(detailId).notifier).load();
}
