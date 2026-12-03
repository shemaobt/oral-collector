import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class AppLabelled extends StatelessWidget {
  const AppLabelled({
    super.key,
    required this.label,
    required this.child,
    this.gap = SpacingScale.s8,
    this.spoken = true,
  });

  /// False for a piece whose own spoken words already carry the label.
  final bool spoken;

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
        spoken ? Semantics(label: label, child: child) : child,
      ],
    );
  }
}
