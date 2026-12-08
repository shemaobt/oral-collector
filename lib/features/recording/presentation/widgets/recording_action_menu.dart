import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';

const double _width = 270;
const double _rowPadding = 18;
const double _lineHeight = 13;

class RecordingActionMenu extends StatefulWidget {
  const RecordingActionMenu({
    super.key,
    required this.canEdit,
    required this.canReplace,
    required this.isFlaggedForCleaning,
    required this.onClassify,
    required this.onDownload,
    required this.onReplace,
    required this.onToggleCleaning,
    required this.onDelete,
    this.onSecondClassification,
  });

  final bool canEdit;
  final bool canReplace;
  final bool isFlaggedForCleaning;
  final VoidCallback onClassify;
  final VoidCallback onDownload;
  final VoidCallback onReplace;
  final VoidCallback onToggleCleaning;
  final VoidCallback onDelete;
  final VoidCallback? onSecondClassification;

  @override
  State<RecordingActionMenu> createState() => _RecordingActionMenuState();
}

class _RecordingActionMenuState extends State<RecordingActionMenu> {
  final _menu = GlobalKey<PopupMenuButtonState<VoidCallback>>();

  PopupMenuItem<VoidCallback> _row(
    VoidCallback act,
    Sign sign,
    String word, {
    bool danger = false,
  }) => PopupMenuItem(
    value: act,
    padding: const EdgeInsets.symmetric(horizontal: _rowPadding),
    child: _MenuRow(sign: sign, word: word, danger: danger),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final w = widget;
    return PopupMenuButton<VoidCallback>(
      key: _menu,
      enabled: false,
      tooltip: '',
      constraints: const BoxConstraints.tightFor(width: _width),
      child: RoundButton.sign(
        sign: Sign.dots,
        turns: 0.25,
        semanticLabel: l10n.common_moreActions,
        onPressed: () => _menu.currentState?.showButtonMenu(),
        size: RoundButtonSize.small,
        tone: RoundButtonTone.resting,
      ),
      onSelected: (act) => act(),
      itemBuilder: (context) => [
        if (w.canEdit) _row(w.onClassify, Sign.tag, l10n.classify_action),
        if (w.onSecondClassification case final open?)
          _row(open, Sign.copy, l10n.recording_secondClassification),
        _row(w.onDownload, Sign.import, l10n.recording_menuDownloadAudio),
        if (w.canEdit) ...[
          if (w.canReplace)
            _row(w.onReplace, Sign.again, l10n.recording_menuReplaceAudio),
          _row(
            w.onToggleCleaning,
            Sign.eraser,
            w.isFlaggedForCleaning
                ? l10n.recording_menuUnmarkCleaning
                : l10n.recording_menuMarkCleaning,
          ),
          const PopupMenuDivider(height: _lineHeight),
          _row(w.onDelete, Sign.trash, l10n.common_delete, danger: true),
        ],
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.sign, required this.word, this.danger = false});

  final Sign sign;
  final String word;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final ink = danger ? AppColors.of(context).error : null;
    return Row(
      children: [
        BrushSign(sign, size: 18, color: ink),
        const SizedBox(width: SpacingScale.s12),
        Expanded(
          child: Text(
            word,
            style: DefaultTextStyle.of(context).style.copyWith(color: ink),
          ),
        ),
      ],
    );
  }
}
