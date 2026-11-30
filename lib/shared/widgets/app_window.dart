import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';

const double _width = 520;

class AppWindow extends StatelessWidget {
  const AppWindow({super.key, required this.child});

  final Widget child;

  static bool contains(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_WindowScope>() != null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(SpacingScale.s24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _width),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.of(context).card,
            borderRadius: BorderRadius.circular(RadiusScale.r24),
            boxShadow: QuestionShadows.of(context),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
              child: _WindowScope(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _WindowScope extends InheritedWidget {
  const _WindowScope({required super.child});

  @override
  bool updateShouldNotify(_WindowScope old) => false;
}
