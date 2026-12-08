import 'dart:math' as math;

import 'package:flutter/material.dart';

const double _edge = 20;
const double _pull = 60;

class LeaveCutGuard extends StatelessWidget {
  const LeaveCutGuard({
    super.key,
    required this.guarding,
    required this.onLeave,
    required this.child,
  });

  final bool guarding;
  final VoidCallback onLeave;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final inset = MediaQuery.paddingOf(context);
    final width = math.max(_edge, rtl ? inset.right : inset.left);
    return PopScope(
      canPop: !guarding,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onLeave();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          if (guarding && Theme.of(context).platform == TargetPlatform.iOS)
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: width,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                excludeFromSemantics: true,
                onHorizontalDragEnd: (drag) {
                  final x = drag.localPosition.dx;
                  final speed = (drag.primaryVelocity ?? 0) * (rtl ? -1 : 1);
                  final flung = speed >= MediaQuery.sizeOf(context).width;
                  if (flung || (rtl ? width - x : x) > _pull) onLeave();
                },
              ),
            ),
        ],
      ),
    );
  }
}
