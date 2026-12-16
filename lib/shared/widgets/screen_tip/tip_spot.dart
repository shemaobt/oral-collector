import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

const double _ring = 3;

class TipSpot extends StatefulWidget {
  const TipSpot({super.key, required this.hole, required this.animation});

  final RRect hole;
  final Animation<double> animation;

  @override
  State<TipSpot> createState() => _TipSpotState();
}

class _TipSpotState extends State<TipSpot> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: MotionScale.spotBeat,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pulse.loopUnless(still: context.motion.still);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _SpotPainter(
      hole: widget.hole,
      animation: widget.animation,
      pulse: _pulse,
      enter: context.motion.enter,
    ),
  );
}

class _SpotPainter extends CustomPainter {
  _SpotPainter({
    required this.hole,
    required this.animation,
    required this.pulse,
    required this.enter,
  }) : super(repaint: Listenable.merge([animation, pulse]));

  final RRect hole;
  final Animation<double> animation;
  final Animation<double> pulse;
  final Curve enter;

  @override
  void paint(Canvas canvas, Size size) {
    final double shown = enter.transform(animation.value);
    final double close =
        MotionScale.spotCloseFrom - (MotionScale.spotCloseFrom - 1) * shown;
    final RRect opening = _scaled(close, close);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(opening),
      ),
      Paint()..color = _fade(MotionScale.spotScrim, shown),
    );
    final double beat = Curves.easeOut.transform(pulse.value);
    final Offset grow = hole.width > hole.height * 2
        ? MotionScale.spotGrowWide
        : MotionScale.spotGrowRound;
    canvas.drawRRect(
      _scaled(1 + beat * grow.dx, 1 + beat * grow.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ring
        ..color = _fade(MotionScale.spotRing, .9 * (1 - beat) * shown),
    );
  }

  Color _fade(Color color, double by) => color.withValues(alpha: color.a * by);

  RRect _scaled(double x, double y) => RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: hole.center,
      width: hole.width * x,
      height: hole.height * y,
    ),
    Radius.elliptical(hole.tlRadiusX * x, hole.tlRadiusY * y),
  );

  @override
  bool shouldRepaint(_SpotPainter old) => old.hole != hole;
}
