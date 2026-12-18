import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'brush_sign.dart';
import 'pressable.dart';

class AppWordButton extends StatelessWidget {
  const AppWordButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.sign,
    this.signSize = 14,
    this.small = false,
    this.padding,
    this.semanticLabel,
    this.quiet = false,
    this.minHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final Sign? sign;
  final double signSize;
  final bool small;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;
  final bool quiet;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: quiet ? c.secondary : c.error,
        disabledForegroundColor: c.secondary,
        minimumSize: Size(0, minHeight ?? (small ? 44 : 52)),
        padding:
            padding ??
            (small ? const EdgeInsets.symmetric(horizontal: 2) : null),
        overlayColor: AppColors.transparent,
        backgroundBuilder: pressLookBackground,
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: small ? 15 : 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: switch (sign) {
        null => Text(label, semanticsLabel: semanticLabel),
        final sign => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            BrushSign(sign, size: signSize, color: c.error),
            Flexible(child: Text(label, semanticsLabel: semanticLabel)),
          ],
        ),
      },
    );
  }
}
