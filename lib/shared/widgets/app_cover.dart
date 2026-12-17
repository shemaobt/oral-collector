import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class AppCover extends StatelessWidget {
  const AppCover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlockSemantics(
    child: Material(
      color: AppColors.of(context).background,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s32),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    ),
  );
}
