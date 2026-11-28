import 'package:flutter/widgets.dart';

import '../../core/theme/context_tokens.dart';

class ArriveSwap extends StatefulWidget {
  const ArriveSwap({super.key, required this.waiting, required this.shapes});

  final bool waiting;
  final Widget shapes;

  @override
  State<ArriveSwap> createState() => _ArriveSwapState();
}

class _ArriveSwapState extends State<ArriveSwap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(vsync: this)
    ..addStatusListener((_) => setState(() {}));

  @override
  void didUpdateWidget(ArriveSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.waiting && !widget.waiting) {
      _leave.duration = context.motion.fast;
      _leave.forward(from: 0);
    } else if (widget.waiting) {
      _leave.value = 0;
    }
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.waiting && !_leave.isAnimating) return const SizedBox.shrink();
    final leave = context.motion.leave;
    return AnimatedBuilder(
      animation: _leave,
      builder: (context, child) =>
          Opacity(opacity: 1 - leave.transform(_leave.value), child: child),
      child: widget.shapes,
    );
  }
}

class Arrive extends StatefulWidget {
  const Arrive({super.key, required this.turn, required this.child});

  final int? turn;
  final Widget child;

  @override
  State<Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<Arrive> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this);
  bool _started = false;
  late Duration _delay;
  late Duration _span;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final turn = widget.turn;
    final motion = context.motion;
    if (turn == null || motion.still) {
      _clock.value = 1;
      return;
    }
    _delay = motion.fast + motion.stagger * turn;
    _span = motion.base;
    _clock.duration = _delay + _span;
    _clock.forward();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, child) {
        if (_clock.isCompleted) return child!;
        final elapsed = _clock.duration! * _clock.value;
        final progress =
            ((elapsed - _delay).inMicroseconds / _span.inMicroseconds).clamp(
              0.0,
              1.0,
            );
        final eased = motion.enter.transform(progress);
        return RepaintBoundary(
          child: IgnorePointer(
            ignoring: progress <= 0,
            child: Opacity(
              opacity: eased,
              child: Transform.translate(
                offset: Offset(0, motion.rise * (1 - eased)),
                child: child,
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
