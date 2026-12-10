import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/review_pendency.dart';
import '../../domain/recording_row_state.dart';
import '../pendency_label.dart';
import '../recording_need_words.dart';

class RecordingNeedsBlock extends StatelessWidget {
  const RecordingNeedsBlock({
    super.key,
    required this.recording,
    required this.canEdit,
    required this.onAction,
    required this.onCompleteFicha,
  });

  final LocalRecordingEntity recording;
  final bool canEdit;
  final ValueChanged<RecordingNeedAction> onAction;
  final VoidCallback onCompleteFicha;

  static bool showsFor(LocalRecordingEntity recording) =>
      recordingNeeds(recording).isNotEmpty ||
      whatIsMissing(recording).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final needs = recordingNeeds(recording);
    final missing = whatIsMissing(recording);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        SectionHeader(title: l10n.recording_needsTitle),
        RowGroup(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final need in needs)
              _NeedRow(
                disc: AppDisc(
                  size: DiscSize.small,
                  tone: DiscTone.failed,
                  child: BrushSign(Sign.info, label: l10n.sendState_needsYou),
                ),
                title: l10n.sendState_needsYou,
                text: needSentence(l10n, need),
                cause: needCause(l10n, need, recording.uploadStopCause),
                button: needActionButton(
                  l10n,
                  need,
                  canEdit: canEdit,
                  onAction: onAction,
                ),
              ),
            if (missing.isNotEmpty)
              _NeedRow(
                disc: AppDisc(
                  size: DiscSize.small,
                  tone: DiscTone.onCard,
                  child: BrushSign(Sign.tag, label: l10n.recording_fichaSign),
                ),
                title: l10n.recording_fichaIncomplete,
                text: missingDetailsLine(l10n, missing),
                button: AppButton(
                  label: l10n.recording_completeFicha,
                  sign: Sign.tag,
                  tone: HandCutButtonTone.quietOnCard,
                  size: HandCutButtonSize.small,
                  onPressed: canEdit ? onCompleteFicha : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Widget needActionButton(
  AppLocalizations l10n,
  RecordingNeed need, {
  required bool canEdit,
  required ValueChanged<RecordingNeedAction> onAction,
}) {
  final action = need.action;
  final (label, sign) = needButton(l10n, action);
  return AppButton(
    label: label,
    sign: sign,
    tone: action == RecordingNeedAction.delete
        ? HandCutButtonTone.danger
        : HandCutButtonTone.ink,
    size: HandCutButtonSize.small,
    onPressed: needActionEnabled(need, canEdit: canEdit)
        ? () => onAction(action)
        : null,
  );
}

class _NeedRow extends StatelessWidget {
  const _NeedRow({
    required this.disc,
    required this.title,
    required this.text,
    required this.button,
    this.cause,
  });

  final Widget disc;
  final String title;
  final String text;
  final String? cause;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final textStyle = textTheme.bodyMedium!.copyWith(
      fontSize: 13,
      color: colors.secondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          disc,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      style: textTheme.bodyLarge!.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                    Text(text, style: textStyle),
                    if (cause case final cause?) Text(cause, style: textStyle),
                  ],
                ),
                button,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
