import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'app_sheet.dart';
import 'app_window.dart';
import 'brush_sign.dart';
import 'hand_cut_disc.dart';
import 'pressable.dart';

const double _minHeight = 62;
const double _disc = 44;
const double _gap = 14;
const double _nameSize = 17;
const double _placeSize = 13;
const double _initialsSize = 15;
const double _checkSize = 18;

class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.name,
    required this.initials,
    required this.onTap,
    this.place,
    this.chosen = false,
  });

  final String name;
  final String initials;
  final String? place;
  final bool chosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fill = AppSheet.contains(context) || AppWindow.contains(context)
        ? colors.pale
        : colors.card;
    final place = this.place?.trim();
    return Semantics(
      button: true,
      selected: chosen,
      enabled: onTap != null,
      excludeSemantics: true,
      label: place == null || place.isEmpty ? name : '$name, $place',
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minHeight),
          child: Row(
            spacing: _gap,
            children: [
              SizedBox.square(
                dimension: _disc,
                child: CustomPaint(
                  painter: HandCutDiscPainter(fill: fill),
                  child: Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: _initialsSize,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 1,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: _nameSize,
                        height: 1.25,
                        fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
                        color: colors.foreground,
                      ),
                    ),
                    if (place != null && place.isNotEmpty)
                      Text(
                        place,
                        style: TextStyle(
                          fontSize: _placeSize,
                          color: colors.secondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (chosen)
                BrushSign(
                  Sign.check,
                  size: _checkSize,
                  color: colors.foreground,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
