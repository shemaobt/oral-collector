import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../project/presentation/notifiers/stats_notifier.dart';
import '../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/providers.dart';
import '../domain/entities/classification.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/pending_metadata_field.dart';
import '../domain/entities/review_pendency.dart';
import '../domain/recording_row_state.dart';
import 'notifiers/imported_together_provider.dart';
import 'notifiers/recording_detail_notifier.dart';
import 'notifiers/recordings_list_notifier.dart';
import 'notifiers/storyteller_names_provider.dart';
import 'widgets/complete_ficha_steps.dart';
import 'widgets/edit_recording_details_sheet.dart';
import 'widgets/second_classification_window.dart';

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

Future<void> changeSecondClassification(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording,
) async {
  final choice = await showSecondClassificationWindow(context, recording);
  if (choice == null || !context.mounted) return;
  await _saveSecondary(context, ref, detailId, recording, choice.values);
}

Future<void> _saveSecondary(
  BuildContext context,
  WidgetRef ref,
  String detailId,
  LocalRecordingEntity recording,
  SecondaryValues? values,
) async {
  final outcome = await ref
      .read(recordingDetailProvider(detailId).notifier)
      .saveSecondary(recording, values);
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
      if (values == null) {
        showQuickNotice(context, l10n.recording_secondaryRemoved);
      }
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
  final notice = quickNoticeOf(context);
  final inProject = recording.serverId != null;
  if (inProject && await _askDeleteEverywhere(context, l10n) != true) {
    return false;
  }

  final list = ref.read(recordingsListNotifierProvider.notifier);
  final result = await list.deleteRecording(recording);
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
    case DeleteRecordingResult.ok || DeleteRecordingResult.alreadyGone:
      break;
  }
  if (result == DeleteRecordingResult.ok && !inProject) {
    Future<void> undo() async {
      if (await list.undoDelete(recording.id)) return;
      notice.show(l10n.common_undoFailed, tone: QuickNoticeTone.failed);
    }

    notice.show(
      l10n.recording_deleted,
      action: QuickNoticeAction.undo(() => unawaited(undo())),
    );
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

Future<bool?> _askDeleteEverywhere(
  BuildContext context,
  AppLocalizations l10n,
) => showAppQuestion<bool>(
  context: context,
  title: l10n.recording_deleteEverywhereTitle,
  message: l10n.recording_deleteEverywhereMessage,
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
      RecordingNeedAction.removeSecondary => _saveSecondary(
        context,
        ref,
        detailId,
        recording,
        null,
      ),
    };
  } finally {
    hold.close();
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
  final others = await _importedWith(ref, recording);
  if (!context.mounted) return;
  return _fichaSteps(context, ref, detailId, recording, others: others);
}

const _given = {
  MissingDetail.genre,
  MissingDetail.register,
  MissingDetail.storyteller,
};

Future<List<LocalRecordingEntity>> _importedWith(
  WidgetRef ref,
  LocalRecordingEntity recording,
) async {
  final repo = ref.read(localRecordingRepositoryProvider);
  final batch = ref
      .read(importedTogetherProvider)
      .where((ids) => ids.contains(recording.id))
      .expand((ids) => ids);
  final kept = [
    for (final id in batch)
      if (id != recording.id) ?await repo.getRecordingEntityById(id),
  ];
  return [
    for (final other in kept)
      if (whatIsMissing(other).any(_given.contains)) other,
  ];
}

Future<List<RecordingMutationResult>> _giveFicha(
  ProviderContainer container,
  LocalRecordingEntity ficha,
  List<LocalRecordingEntity> others,
) async => [
  for (final other in others) ?await _takeFicha(container, other.id, ficha),
];

Future<RecordingMutationResult?> _takeFicha(
  ProviderContainer container,
  String id,
  LocalRecordingEntity ficha,
) async {
  final hold = container.listen(
    recordingDetailProvider(id).notifier,
    (_, _) {},
  );
  try {
    return await hold.read().takeFichaOf(ficha);
  } finally {
    hold.close();
  }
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
  List<LocalRecordingEntity> others = const [],
}) async {
  final provider = recordingDetailProvider(detailId);
  final container = ProviderScope.containerOf(context, listen: false);
  final held = container.listen(provider, (_, _) {});
  try {
    var forOthers = false;
    final saves = <Future<RecordingMutationResult>>[];
    Future<RecordingMutationResult> track(
      Future<RecordingMutationResult> save,
    ) {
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
      asks: askAll ? FichaAsks.all : FichaAsks.missing,
      others: others.isEmpty
          ? null
          : (
              names: [for (final other in others) other.title ?? ''],
              use: () => forOthers = true,
            ),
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
                tried: {PendingMetadataField.description},
              ),
        );
      },
    );
    final outcomes = await Future.wait(saves);
    final given = forOthers
        ? await _giveFicha(
            container,
            held.read().recording ?? recording,
            others,
          )
        : const <RecordingMutationResult>[];
    if (!context.mounted) return;
    final now = ref.read(provider).recording;
    if (given.any(
      (outcome) => !const {
        RecordingMutationResult.success,
        RecordingMutationResult.savedLocallyOnly,
      }.contains(outcome),
    )) {
      showQuickNotice(
        context,
        AppLocalizations.of(context).recording_updateFailed,
        tone: QuickNoticeTone.failed,
      );
    } else if ([
      ...outcomes,
      ...given,
    ].contains(RecordingMutationResult.savedLocallyOnly)) {
      showSavedOnDeviceOnly(context);
    } else if (!askAll && now != null && whatIsMissing(now).isEmpty) {
      showQuickNotice(
        context,
        AppLocalizations.of(context).recording_fichaComplete,
      );
    }
  } finally {
    held.close();
  }
}
