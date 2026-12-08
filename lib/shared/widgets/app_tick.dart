import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_opacity.dart';
import '../../core/theme/app_shadows.dart';
import 'brush_sign.dart';
import 'hand_cut_rect.dart';
import 'printed_shadow_scope.dart';

const double _size = 26;
const double _radius = 6;
const double _signSize = 16;
const double _minHeight = 44;
const double _gap = 12;
const double _sentenceTop = 2;

class AppTick extends StatelessWidget {
  const AppTick({
    super.key,
    required this.marked,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.sentence = false,
    this.compact = false,
    this.onCard = false,
  });

  static const double textInset = _size + _gap;

  final bool marked;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? semanticLabel;
  final bool sentence;
  final bool compact;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final shadows = PrintedShadows.of(context);
    final enabled = onChanged != null;
    final printed = enabled && !PrintedShadowScope.paints(context);
    final shadow = marked ? shadows.ink : shadows.paper;
    final box = SizedBox.square(
      dimension: _size,
      child: CustomPaint(
        painter: HandCutRectPainter(
          fill: marked
              ? colors.primary
              : onCard
              ? colors.pale
              : colors.card,
          radius: _radius,
          shadow: printed ? shadow : null,
          shadowOffset: markShadowOffset,
        ),
        child: marked
            ? Center(
                child: BrushSign(
                  Sign.check,
                  size: _signSize,
                  color: colors.card,
                ),
              )
            : null,
      ),
    );
    final text = label;
    final style = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(color: colors.foreground);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minHeight),
      child: Padding(
        padding: EdgeInsets.only(top: sentence ? _sentenceTop : 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: sentence
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          spacing: _gap,
          children: [
            box,
            if (text != null)
              Expanded(
                child: Text(
                  text,
                  style: sentence
                      ? style?.copyWith(fontSize: 15, height: 1.4)
                      : compact
                      ? style?.copyWith(fontSize: 15)
                      : style,
                ),
              ),
          ],
        ),
      ),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        checked: marked,
        enabled: enabled,
        label: semanticLabel ?? text,
        onTap: enabled ? () => onChanged!(!marked) : null,
        excludeSemantics: true,
        child: Opacity(
          opacity: enabled ? 1 : OpacityScale.o40,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: enabled ? () => onChanged!(!marked) : null,
              child: row,
            ),
          ),
        ),
      ),
    );
  }
}
