import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import 'app_window.dart';
import 'brush_sign.dart';
import 'hand_cut_button_style.dart';

export 'hand_cut_button_style.dart' show HandCutButtonSize, HandCutButtonTone;

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.sign,
    this.signTurns = 0,
    this.tone = HandCutButtonTone.ink,
    this.size = HandCutButtonSize.regular,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final Sign? sign;
  final double signTurns;
  final HandCutButtonTone tone;
  final HandCutButtonSize size;

  @override
  Widget build(BuildContext context) {
    final sign = this.sign;
    return FilledButton(
      onPressed: onPressed,
      style: handCutButtonStyle(
        AppColors.of(context),
        PrintedShadows.of(context),
        tone == HandCutButtonTone.quietOnCard && AppWindow.contains(context)
            ? HandCutButtonTone.quiet
            : tone,
        Theme.of(context).textTheme.labelLarge,
        size: size,
        dark: Theme.of(context).brightness == Brightness.dark,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sign != null) ...[
            BrushSign(sign, size: size.signSize, turns: signTurns),
            SizedBox(width: size.signGap),
          ],
          Flexible(child: Text(label, semanticsLabel: semanticLabel)),
        ],
      ),
    );
  }
}
