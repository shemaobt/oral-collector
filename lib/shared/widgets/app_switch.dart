import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_opacity.dart';
import '../../core/theme/app_shadows.dart';
import 'hand_cut_disc.dart';
import 'hand_cut_rect.dart';
import 'pressable.dart';
import 'printed_shadow_scope.dart';

const double _width = 52;
const double _height = 30;
const double _radius = 15;
const double _knob = 24;
const double _inset = 3;

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final shadows = PrintedShadows.of(context);
    final enabled = onChanged != null;
    final printed = enabled && !PrintedShadowScope.paints(context);
    final track = CustomPaint(
      size: const Size(_width, _height),
      painter: HandCutRectPainter(
        fill: on ? colors.primary : colors.pale,
        radius: _radius,
        shadow: printed ? (on ? shadows.ink : shadows.paper) : null,
        shadowOffset: markShadowOffset,
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: _inset,
            start: on ? null : _inset,
            end: on ? _inset : null,
            child: CustomPaint(
              size: const Size.square(_knob),
              painter: HandCutDiscPainter(fill: on ? colors.card : colors.knob),
            ),
          ),
        ],
      ),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        toggled: on,
        enabled: enabled,
        onTap: enabled ? () => onChanged!(!on) : null,
        excludeSemantics: true,
        child: Opacity(
          opacity: enabled ? 1 : OpacityScale.o40,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: enabled ? () => onChanged!(!on) : null,
              borderRadius: BorderRadius.circular(_radius),
              child: PointerPress(
                builder: (context, down) => PressLook(
                  down: down && enabled,
                  child: SizedBox(width: _width, height: _height, child: track),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
