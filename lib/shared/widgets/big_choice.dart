import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import 'app_sheet.dart';
import 'app_window.dart';
import 'brush_sign.dart';
import 'hand_cut_disc.dart';
import 'pressable.dart';

const double _disc = 56;
const double _square = 64;
const double _initialsSize = 17;
const double _personSignSize = 18;
const double _genreSignSize = 30;
const double _nameSize = 13;

enum _Mark { person, genre }

class BigChoice extends StatelessWidget {
  const BigChoice.person({
    super.key,
    required this.label,
    required this.chosen,
    required this.onTap,
    this.initials,
    this.sign,
    this.semanticLabel,
  }) : _mark = _Mark.person,
       onCard = false;

  const BigChoice.genre({
    super.key,
    required this.label,
    required this.sign,
    required this.chosen,
    required this.onTap,
    this.semanticLabel,
    this.onCard = false,
  }) : _mark = _Mark.genre,
       initials = null;

  final String label;
  final String? semanticLabel;
  final bool chosen;
  final VoidCallback? onTap;
  final String? initials;
  final Sign? sign;
  final _Mark _mark;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final shadows = PrintedShadows.of(context);
    final inWindow = AppWindow.contains(context);
    final fill = chosen
        ? colors.primary
        : onCard || inWindow || AppSheet.contains(context)
        ? colors.pale
        : colors.card;
    final shadow = chosen
        ? shadows.ink
        : inWindow
        ? null
        : shadows.paper;
    final ink = chosen ? colors.card : colors.foreground;
    final (size, content) = switch (_mark) {
      _Mark.person => (
        _disc,
        initials == null
            ? BrushSign(sign ?? Sign.plus, size: _personSignSize, color: ink)
            : Text(
                initials!,
                style: TextStyle(
                  fontSize: _initialsSize,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
      ),
      _Mark.genre => (
        _square,
        BrushSign(sign!, size: _genreSignSize, color: ink),
      ),
    };
    final mark = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: HandCutDiscPainter(fill: fill, shadow: shadow),
        child: Center(child: content),
      ),
    );
    return Semantics(
      button: true,
      selected: chosen,
      enabled: onTap != null,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: SpacingScale.s8,
          children: [
            mark,
            _Name(
              label,
              style: TextStyle(
                fontSize: _nameSize,
                height: 1.2,
                fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
                color: colors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.label, {required this.style});

  final String label;
  final TextStyle style;

  bool _fits(TextScaler scaler, double width, TextDirection direction) {
    TextPainter painter(String text, int? lines) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: lines,
    )..layout(maxWidth: width);
    final whole = painter(label, 2);
    final words = [for (final word in label.split(' ')) painter(word, null)];
    final fits =
        !whole.didExceedMaxLines &&
        words.every(
          (word) =>
              word.width <= width && word.computeLineMetrics().length == 1,
        );
    whole.dispose();
    for (final word in words) {
      word.dispose();
    }
    return fits;
  }

  @override
  Widget build(BuildContext context) {
    final system =
        MediaQuery.textScalerOf(context).scale(_nameSize) / _nameSize;
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        var factor = system;
        while (factor > 1 &&
            !_fits(TextScaler.linear(factor), box.maxWidth, direction)) {
          factor -= 0.05;
        }
        return Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          textScaler: TextScaler.linear(factor),
          style: style,
        );
      },
    );
  }
}

class BigChoiceRow extends StatelessWidget {
  const BigChoiceRow({super.key, required this.choices});

  final List<BigChoice> choices;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        for (final choice in choices) Expanded(child: choice),
        for (var i = choices.length; i < 4; i++) const Spacer(),
      ],
    );
  }
}
