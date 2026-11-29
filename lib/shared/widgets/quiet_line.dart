import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'brush_sign.dart';

class QuietLine extends StatelessWidget {
  const QuietLine({
    super.key,
    required this.sign,
    required this.text,
    this.fill = false,
    this.opens = false,
  });

  final Sign sign;
  final String text;
  final bool fill;
  final bool opens;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.of(context).secondary;
    final label = Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: muted,
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
          children: [
            BrushSign(sign, size: 18, color: muted),
            const SizedBox(width: 10),
            if (fill) Expanded(child: label) else label,
            if (opens) ...[
              const SizedBox(width: 10),
              BrushSign(Sign.next, size: 14, color: muted),
            ],
          ],
        ),
      ),
    );
  }
}
