import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'brush_sign.dart';
import 'pressable.dart';

class AppLink extends StatelessWidget {
  const AppLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.sign,
    this.flush = false,
  });

  static const double flushInset = 2;

  final String label;
  final VoidCallback? onPressed;
  final Sign? sign;
  final bool flush;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final base = Theme.of(context).textTheme.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      decoration: TextDecoration.underline,
      decorationThickness: 1.5,
    );
    return TextButton(
      onPressed: onPressed,
      style:
          TextButton.styleFrom(
            foregroundColor: c.foreground,
            disabledForegroundColor: c.secondary,
            minimumSize: const Size(0, 44),
            visualDensity: VisualDensity.standard,
            padding: flush
                ? const EdgeInsets.symmetric(horizontal: flushInset)
                : null,
            overlayColor: AppColors.transparent,
            backgroundBuilder: pressLookBackground,
          ).copyWith(
            textStyle: WidgetStateProperty.resolveWith(
              (states) => base?.copyWith(
                decorationColor: states.contains(WidgetState.disabled)
                    ? c.secondary
                    : c.foreground,
              ),
            ),
          ),
      child: switch (sign) {
        null => Text(label),
        final sign => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            BrushSign(sign, size: 14, color: c.foreground),
            Flexible(child: Text(label)),
          ],
        ),
      },
    );
  }
}
