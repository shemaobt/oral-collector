import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class AppLabelled extends StatelessWidget {
  const AppLabelled({
    super.key,
    required this.label,
    required this.child,
    this.gap = SpacingScale.s8,
  });

  final double gap;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.of(context).secondary,
            ),
          ),
        ),
        Semantics(label: label, child: child),
      ],
    );
  }
}
