import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';

class KitItem extends StatelessWidget {
  const KitItem({
    super.key,
    required this.label,
    required this.child,
    this.width = 96,
  });

  final String label;
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: SpacingScale.s8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.of(context).secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class KitWrap extends StatelessWidget {
  const KitWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SpacingScale.s12,
      runSpacing: SpacingScale.s20,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: children,
    );
  }
}
