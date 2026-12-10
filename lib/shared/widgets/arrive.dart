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
  const Arrive({
    super.key,
    required this.turn,
    this.afterShapes = true,
    required this.child,
  });

  final int? turn;
  final bool afterShapes;
  final Widget child;

  @override
  State<Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<Arrive> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this);
  late Animation<double> _shown = _clock;
  double _begin = 0;
  bool _started = false;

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
    final lead = widget.afterShapes ? motion.fast : Duration.zero;
    final delay = lead + motion.stagger * turn;
    final total = delay + motion.base;
    _begin = delay.inMicroseconds / total.inMicroseconds;
    _shown = CurvedAnimation(
      parent: _clock,
      curve: Interval(_begin, 1, curve: motion.enter),
    );
    _clock.duration = total;
    _clock.forward();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rise = context.motion.rise;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _clock,
        builder: (context, child) => IgnorePointer(
          ignoring: _clock.value <= _begin,
          child: Opacity(
            opacity: _shown.value,
            child: Transform.translate(
              offset: Offset(0, rise * (1 - _shown.value)),
              child: child,
            ),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
