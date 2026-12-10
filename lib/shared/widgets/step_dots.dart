import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

const double _dot = 8;
const double _nowWidth = 22;
const double _gap = 6;

class StepDots extends StatelessWidget {
  const StepDots({
    super.key,
    required this.step,
    required this.count,
    required this.semanticLabel,
  });

  final int step;
  final int count;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          for (var i = 1; i <= count; i++)
            DecoratedBox(
              decoration: BoxDecoration(
                color: i < step
                    ? colors.primary
                    : i == step
                    ? colors.accent
                    : colors.border,
                borderRadius: BorderRadius.circular(_dot / 2),
              ),
              child: SizedBox(
                width: i == step ? _nowWidth : _dot,
                height: _dot,
              ),
            ),
        ],
      ),
    );
  }
}
