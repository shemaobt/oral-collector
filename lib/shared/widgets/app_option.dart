import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import 'brush_sign.dart';
import 'hand_cut_rect.dart';
import 'pressable.dart';
import 'printed_shadow_scope.dart';

const double _minHeight = 56;
const double _padX = 14;
const double _padY = 8;
const double _radius = 14;
const double _gap = 12;
const double _lineGap = 2;
const double _checkSize = 18;
const double _signSize = 18;

class AppOption extends StatelessWidget {
  const AppOption({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.explanation,
    this.sign,
    this.onCard = false,
  });

  final String title;
  final String? explanation;
  final Sign? sign;
  final bool selected;
  final VoidCallback onTap;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final shadows = PrintedShadows.of(context);
    final text = Theme.of(context).textTheme;
    final fill = selected
        ? colors.primary
        : onCard
        ? colors.pale
        : colors.card;
    final shadow = selected ? shadows.ink : shadows.paper;
    final titleColor = selected ? colors.card : colors.foreground;
    final explanationColor = selected
        ? colors.card.withValues(alpha: 0.8)
        : colors.secondary;
    final line = explanation;

    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      onTap: onTap,
      excludeSemantics: true,
      label: line == null ? title : '$title. $line',
      child: Pressable(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: PrintedShadowScope(
          child: CustomPaint(
            painter: HandCutRectPainter(
              fill: fill,
              radius: _radius,
              shadow: shadow,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _padX,
                  vertical: _padY,
                ),
                child: Row(
                  spacing: _gap,
                  children: [
                    if (sign case final sign?)
                      BrushSign(sign, size: _signSize, color: titleColor),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _lineGap,
                        children: [
                          Text(
                            title,
                            style: text.bodyLarge?.copyWith(
                              fontSize: 17,
                              height: 1.25,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: titleColor,
                            ),
                          ),
                          if (line != null)
                            Text(
                              line,
                              style: text.bodySmall?.copyWith(
                                color: explanationColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (selected)
                      BrushSign(
                        Sign.check,
                        size: _checkSize,
                        color: colors.card,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
