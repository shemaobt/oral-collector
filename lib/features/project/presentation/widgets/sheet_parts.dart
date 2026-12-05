import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';

class SheetTitle extends StatelessWidget {
  const SheetTitle(
    this.text, {
    super.key,
    required this.closing,
    this.fontSize = 32,
  });

  final String text;
  final bool closing;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: fontSize,
                height: 1.1,
              ),
            ),
          ),
          RoundButton.sign(
            sign: Sign.plus,
            size: RoundButtonSize.small,
            turns: 0.125,
            tone: RoundButtonTone.onCard,
            semanticLabel: AppLocalizations.of(context).common_close,
            onPressed: closing ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class LabelledField extends StatelessWidget {
  const LabelledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.of(context).secondary,
          ),
        ),
        child,
      ],
    );
  }
}
