import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';

const double _width = 520;

class AppWindow extends StatelessWidget {
  const AppWindow({
    super.key,
    required this.child,
    this.scrollable = true,
    this.width = _width,
  });

  final Widget child;
  final bool scrollable;
  final double width;

  static bool contains(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_WindowScope>() != null;

  @override
  Widget build(BuildContext context) {
    const EdgeInsets inner = EdgeInsets.fromLTRB(22, 24, 22, 18);
    return Padding(
      padding: const EdgeInsets.all(SpacingScale.s24).copyWith(
        bottom: SpacingScale.s24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.of(context).card,
            borderRadius: BorderRadius.circular(RadiusScale.r24),
            boxShadow: QuestionShadows.of(context),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: _WindowScope(
                child: scrollable
                    ? SingleChildScrollView(padding: inner, child: child)
                    : Padding(padding: inner, child: child),
              ),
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
