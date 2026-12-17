import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../app_disc.dart';
import '../brush_sign.dart';
import 'tip_balloon.dart';
import 'tip_spot.dart';

const double _maxWidth = 342;
const double _side = SpacingScale.s24;
const double _gap = SpacingScale.s20;
const double _edge = SpacingScale.s8;
const double _corner = RadiusScale.r24 + 11;

class ScreenTipLayer extends StatelessWidget {
  const ScreenTipLayer({
    super.key,
    required this.target,
    required this.animation,
    required this.round,
    required this.sign,
    required this.title,
    required this.message,
    required this.button,
    required this.onClose,
  });

  final Rect target;
  final Animation<double> animation;
  final bool round;
  final Sign sign;
  final String title;
  final String message;
  final String button;
  final VoidCallback onClose;

  RRect get _hole {
    final Rect around = target.inflate(round ? 8 : 6);
    return RRect.fromRectAndRadius(
      around,
      Radius.circular(round ? around.shortestSide / 2 : RadiusScale.r20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final Size screen = media.size;
    final RRect hole = _hole;
    final double over = hole.top - _gap - media.viewPadding.top - _edge;
    final double under =
        screen.height - media.viewPadding.bottom - _edge - hole.bottom - _gap;
    final bool above = over > under;
    final double width = math.min(_maxWidth, screen.width - _side * 2);
    final double left = (screen.width - width) / 2;
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: TipSpot(hole: hole, animation: animation),
            ),
          ),
        ),
        Positioned(
          left: left,
          width: width,
          top: above ? null : hole.bottom + _gap,
          bottom: above ? screen.height - hole.top + _gap : null,
          child: _arriving(
            context,
            above: above,
            child: TipBalloon(
              sign: sign,
              tone: round ? DiscTone.record : DiscTone.action,
              title: title,
              message: message,
              button: button,
              onClose: onClose,
              maxHeight: math.max(0, above ? over : under),
              pointAt: (target.center.dx - left).clamp(
                _corner,
                width - _corner,
              ),
              above: above,
            ),
          ),
        ),
      ],
    );
  }

  Widget _arriving(
    BuildContext context, {
    required bool above,
    required Widget child,
  }) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: context.motion.enter,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(
          begin: MotionScale.spotArriveScale,
          end: 1,
        ).animate(curved),
        alignment: above ? Alignment.bottomCenter : Alignment.topCenter,
        child: child,
      ),
    );
  }
}
