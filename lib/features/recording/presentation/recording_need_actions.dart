import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../project/presentation/notifiers/stats_notifier.dart';
import '../../storyteller/domain/entities/storyteller.dart';
import '../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/pending_metadata_field.dart';
import '../domain/entities/review_pendency.dart';
import '../domain/recording_row_state.dart';
import 'notifiers/recording_detail_notifier.dart';
import 'notifiers/recordings_list_notifier.dart';
import 'notifiers/storyteller_names_provider.dart';
import 'widgets/complete_ficha_steps.dart';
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

Future<bool> deleteRecording(
  BuildContext context,
  WidgetRef ref,
  LocalRecordingEntity recording,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showAppQuestion<bool>(
    context: context,
    title: l10n.recording_deleteTitle,
    message: l10n.recording_deleteMessage,
    actionsBuilder: (dialog) => [
      AppButton(
        label: l10n.common_cancel,
        tone: HandCutButtonTone.quiet,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(dialog).pop(false),
      ),
      AppButton(
        label: l10n.common_delete,
        tone: HandCutButtonTone.danger,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(dialog).pop(true),
      ),
    ],
  );
  if (confirmed != true) return false;

  final result = await ref
      .read(recordingsListNotifierProvider.notifier)
      .deleteRecording(recording);
  if (!context.mounted) return false;
  switch (result) {
    case DeleteRecordingResult.forbidden:
      showQuickNotice(
        context,
        l10n.recording_deleteNoPermission,
        tone: QuickNoticeTone.failed,
      );
      return false;
    case DeleteRecordingResult.failed:
      showQuickNotice(
        context,
        l10n.recording_deleteFailed,
        tone: QuickNoticeTone.failed,
      );
      return false;
    case DeleteRecordingResult.ok:
      break;
  }
  if (ref.read(syncNotifierProvider).isOnline) {
    unawaited(
      ref
          .read(statsNotifierProvider.notifier)
          .fetchGenreStats(recording.projectId),
    );
  }
  return true;
}

Future<void> runNeedAction(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity listed,
  RecordingNeedAction action, {
  required Future<void> Function() delete,
}) async {
  final provider = recordingDetailProvider(detailId);
  final hold = ref.listenManual(provider, (_, _) {});
  try {
    if (ref.read(provider).recording == null) {
      await ref.read(provider.notifier).load();
    }
    if (!context.mounted) return;
    final recording = ref.read(provider).recording ?? listed;
    await switch (action) {
      RecordingNeedAction.rename || RecordingNeedAction.editAgain =>
        openEditDetails(context, ref, detailId, recording),
      RecordingNeedAction.writeDescription => openEditDetails(
        context,
        ref,
        detailId,
        recording,
        forDescription: true,
      ),
      RecordingNeedAction.retry => retryUpload(ref, detailId, recording),
      RecordingNeedAction.delete => delete(),
      RecordingNeedAction.removeSecondary => clearSecondaryClassification(
        context,
        ref,
        detailId,
        recording,
      ),
    };
  } finally {
    hold.close();
  }
}

Future<void> _changeStoryteller(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording,
  Storyteller? storyteller,
) async {
  final result = await ref
      .read(recordingDetailProvider(detailId).notifier)
      .setStoryteller(recording, storyteller);
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  switch (result) {
    case RecordingMutationResult.forbidden:
      showQuickNotice(
        context,
        l10n.recording_updateNoPermission,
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
      break;
  }
}

Future<void> completeFicha(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording,
) async {
  final missing = whatIsMissing(recording);
  if (missing.contains(MissingDetail.storyteller)) {
    unawaited(
      ref
          .read(projectStorytellersNotifierProvider.notifier)
          .fetch(recording.projectId),
    );
  }
  if (missing.isEmpty) return;
  return _fichaSteps(context, ref, detailId, recording);
}

Future<void> classifyRecording(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording,
) => _fichaSteps(context, ref, detailId, recording, askAll: true);

Future<void> _fichaSteps(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording, {
  bool askAll = false,
}) async {
  final provider = recordingDetailProvider(detailId);
  final saves = <Future<RecordingMutationResult>>[];
  final tried = <PendingMetadataField>{};
  Future<RecordingMutationResult> track(Future<RecordingMutationResult> save) {
    saves.add(save);
    return save;
  }

  await showCompleteFichaSteps(
    context,
    recording: recording,
    storyteller: storytellerNameOf(
      recording,
      resolved: ref.read(provider).resolvedStoryteller,
      names: ref.read(storytellerNamesProvider).valueOrNull,
    ),
    askAll: askAll,
    onAnswer: (answer) => track(
      ref
          .read(provider.notifier)
          .saveClassification(answer, reclassify: askAll),
    ),
    onStoryteller: (storyteller) => track(
      ref
          .read(provider.notifier)
          .setStoryteller(
            ref.read(provider).recording ?? recording,
            storyteller,
          ),
    ),
    onDescription: (description) {
      final now = ref.read(provider).recording ?? recording;
      return track(
        ref
            .read(provider.notifier)
            .saveDetails(
              now,
              title: (now.title ?? '').trim(),
              description: description,
              tried: tried,
            ),
      );
    },
  );
  final outcomes = await Future.wait(saves);
  if (outcomes.contains(RecordingMutationResult.savedLocallyOnly) &&
      context.mounted) {
    showSavedOnDeviceOnly(context);
  }
}
