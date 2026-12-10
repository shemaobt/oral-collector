import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_disc.dart';
import 'brush_sign.dart';
import 'pressable.dart';

enum RoundButtonSize {
  small(DiscSize.medium),
  player(DiscSize.player),
  medium(DiscSize.large),
  big(DiscSize.big),
  huge(DiscSize.huge);

  const RoundButtonSize(this.disc);

  final DiscSize disc;

  double get diameter => disc.diameter;
}

enum RoundButtonTone {
  resting(DiscTone.resting),
  onCard(DiscTone.onCard),
  action(DiscTone.action),
  record(DiscTone.record),
  live(DiscTone.live),
  working(DiscTone.working);

  const RoundButtonTone(this.disc);

  final DiscTone disc;
}

class RoundButton extends StatelessWidget {
  const RoundButton.sign({
    super.key,
    required this.sign,
    required this.semanticLabel,
    this.onPressed,
    this.size = RoundButtonSize.medium,
    this.tone = RoundButtonTone.action,
    this.signSize = 18,
    this.turns = 0,
    this.signColor,
  });

  static const double minTouchTarget = 48;

  final Sign sign;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final RoundButtonSize size;
  final RoundButtonTone tone;
  final double signSize;
  final double turns;
  final Color? signColor;

  @override
  Widget build(BuildContext context) {
    final target = math.max(size.diameter, minTouchTarget);

    return Semantics(
      label: semanticLabel,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      onTap: onPressed,
      child: SizedBox.square(
        dimension: target,
        child: Pressable(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Center(
            child: AppDisc(
              size: size.disc,
              tone: tone.disc,
              pressable: true,
              enabled: onPressed != null,
              child: BrushSign(
                sign,
                size: signSize,
                turns: turns,
                color: signColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
