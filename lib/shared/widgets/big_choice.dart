import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import 'app_window.dart';
import 'brush_sign.dart';
import 'hand_cut_disc.dart';
import 'hand_cut_rect.dart';
import 'pressable.dart';

const double _disc = 56;
const double _square = 64;
const double _initialsSize = 17;
const double _plusSize = 18;
const double _genreSignSize = 28;
const double _nameSize = 13;

enum _Mark { person, genre }

class BigChoice extends StatelessWidget {
  const BigChoice.person({
    super.key,
    required this.label,
    required this.chosen,
    required this.onTap,
    this.initials,
  }) : _mark = _Mark.person,
       sign = null;

  const BigChoice.genre({
    super.key,
    required this.label,
    required this.sign,
    required this.chosen,
    required this.onTap,
  }) : _mark = _Mark.genre,
       initials = null;

  final String label;
  final bool chosen;
  final VoidCallback? onTap;
  final String? initials;
  final Sign? sign;
  final _Mark _mark;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final shadows = PrintedShadows.of(context);
    final onSheet = AppWindow.contains(context);
    final fill = chosen
        ? colors.primary
        : onSheet
        ? colors.pale
        : colors.card;
    final shadow = chosen
        ? shadows.ink
        : onSheet
        ? null
        : shadows.paper;
    final ink = chosen ? colors.card : colors.foreground;
    final mark = switch (_mark) {
      _Mark.person => SizedBox.square(
        dimension: _disc,
        child: CustomPaint(
          painter: HandCutDiscPainter(fill: fill, shadow: shadow),
          child: Center(
            child: initials == null
                ? BrushSign(Sign.plus, size: _plusSize, color: ink)
                : Text(
                    initials!,
                    style: TextStyle(
                      fontSize: _initialsSize,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
          ),
        ),
      ),
      _Mark.genre => SizedBox.square(
        dimension: _square,
        child: CustomPaint(
          painter: HandCutRectPainter(
            fill: fill,
            radius: RadiusScale.r20,
            shadow: shadow,
          ),
          child: Center(
            child: BrushSign(sign!, size: _genreSignSize, color: ink),
          ),
        ),
      ),
    };
    return Semantics(
      button: true,
      selected: chosen,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: SpacingScale.s8,
          children: [
            mark,
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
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

class BigChoiceRow extends StatelessWidget {
  const BigChoiceRow({super.key, required this.choices});

  final List<BigChoice> choices;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [for (final choice in choices) Expanded(child: choice)],
    );
  }
}
