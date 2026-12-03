// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';

/// The detail screen's overflow action menu, shown only when the user can edit.
/// Extracted from recording_detail_screen's build() (ENG-194 PR-B); the parent
/// keeps the `canEdit` gate.
class RecordingActionMenu extends StatefulWidget {
  const RecordingActionMenu({
    super.key,
    required this.colors,
    required this.isUnclassified,
    required this.isFlaggedForCleaning,
    required this.onToggleCleaning,
    required this.onTrim,
    required this.onExport,
    required this.onReplace,
    required this.onMove,
    required this.onClassify,
    required this.onDelete,
  });

  final AppColorSet colors;
  final bool isUnclassified;
  final bool isFlaggedForCleaning;
  final VoidCallback onToggleCleaning;
  final VoidCallback onTrim;
  final VoidCallback onExport;
  final VoidCallback onReplace;
  final VoidCallback onMove;
  final VoidCallback onClassify;
  final VoidCallback onDelete;

  @override
  State<RecordingActionMenu> createState() => _RecordingActionMenuState();
}

class _RecordingActionMenuState extends State<RecordingActionMenu> {
  final _menu = GlobalKey<PopupMenuButtonState<String>>();

  AppColorSet get colors => widget.colors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final w = widget;
    return PopupMenuButton<String>(
      key: _menu,
      enabled: false,
      tooltip: '',
      child: RoundButton.sign(
        sign: Sign.dots,
        turns: 0.25,
        semanticLabel: l10n.common_moreActions,
        onPressed: () => _menu.currentState?.showButtonMenu(),
        size: RoundButtonSize.small,
        tone: RoundButtonTone.resting,
      ),
      onSelected: (value) {
        switch (value) {
          case 'trim':
            w.onTrim();
          case 'export':
            w.onExport();
          case 'replace':
            w.onReplace();
          case 'move':
            w.onMove();
          case 'classify':
            w.onClassify();
          case 'cleaning':
            w.onToggleCleaning();
          case 'delete':
            w.onDelete();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'trim',
          child: Row(
            children: [
              const Icon(LucideIcons.scissors, size: 18),
              const SizedBox(width: SpacingScale.s12),
              Text(l10n.recording_splitRecording),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'export',
          child: Row(
            children: [
              const Icon(LucideIcons.share2, size: 18),
              const SizedBox(width: SpacingScale.s12),
              Text(l10n.recording_exportAudio),
            ],
          ),
        ),
        if (w.isUnclassified)
          PopupMenuItem(
            value: 'classify',
            child: Row(
              children: [
                Icon(LucideIcons.tag, size: 18, color: colors.accent),
                const SizedBox(width: SpacingScale.s12),
                Text(l10n.classify_action),
              ],
            ),
          )
        else
          PopupMenuItem(
            value: 'move',
            child: Row(
              children: [
                const Icon(LucideIcons.folderInput, size: 18),
                const SizedBox(width: SpacingScale.s12),
                Text(l10n.recording_moveCategory),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'cleaning',
          child: Row(
            children: [
              Icon(
                w.isFlaggedForCleaning
                    ? LucideIcons.checkCircle
                    : LucideIcons.alertCircle,
                size: 18,
              ),
              const SizedBox(width: SpacingScale.s12),
              Text(
                w.isFlaggedForCleaning
                    ? l10n.action_clearFlag
                    : l10n.action_flagClean,
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'replace',
          child: Row(
            children: [
              Icon(LucideIcons.refreshCw, size: 18, color: colors.error),
              const SizedBox(width: SpacingScale.s12),
              Text(
                l10n.recording_replaceAudio,
                style: TextStyle(color: colors.error),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(LucideIcons.trash2, size: 18, color: colors.error),
              const SizedBox(width: SpacingScale.s12),
              Text(l10n.common_delete, style: TextStyle(color: colors.error)),
            ],
          ),
        ),
      ],
    );
  }
}
