import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';

class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.child,
    this.padding = defaultPadding,
    this.radius = 22,
    this.outlined = false,
  });

  static const defaultPadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 4,
  );

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        border: outlined
            ? Border.all(color: colors.foreground, width: 2)
            : null,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: ShadowTints.of(context).edge,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
