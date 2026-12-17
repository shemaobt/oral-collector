import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/context_tokens.dart';
import 'brush_number.dart';

class RecordingCountdown extends StatefulWidget {
  const RecordingCountdown({
    super.key,
    required this.onStart,
    required this.onGone,
  });

  final Future<bool> Function() onStart;
  final VoidCallback onGone;

  @override
  State<RecordingCountdown> createState() => _RecordingCountdownState();
}

class _RecordingCountdownState extends State<RecordingCountdown>
    with TickerProviderStateMixin {
  static const _second = Duration(seconds: 1);
  static const _numberHeight = 240.0;

  late final AnimationController _rise = AnimationController(vsync: this);
  late final AnimationController _reveal = AnimationController(vsync: this);
  late Timer _tick;
  int _number = 3;

  @override
  void initState() {
    super.initState();
    _tick = Timer(_second, _next);
  }

  void _next() {
    if (_number == 1) {
      unawaited(_leave());
      return;
    }
    setState(() => _number--);
    _tick = Timer(_second, _next);
  }

  Future<void> _leave() async {
    _rise.duration = _reveal.duration = context.motion.slow;
    final risen = _rise.forward();
    final started = await widget.onStart();
    if (!mounted) return;
    if (started) await Future.wait([risen, _reveal.forward()]);
    if (mounted) widget.onGone();
  }

  @override
  void dispose() {
    _tick.cancel();
    _rise.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final motion = context.motion;
    final current = ValueKey(_number);
    final number = TweenAnimationBuilder<double>(
      key: current,
      tween: Tween(begin: 0, end: 1),
      duration: motion.base,
      curve: motion.enter,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(
          scale:
              MotionScale.countEnterScale +
              (1 - MotionScale.countEnterScale) * t,
          child: child,
        ),
      ),
      child: BrushNumber(
        '$_number',
        height: _numberHeight,
        color: colors.count,
      ),
    );
    return AnimatedBuilder(
      animation: Listenable.merge([_rise, _reveal]),
      builder: (context, child) {
        final risen = motion.enter.transform(_rise.value);
        final revealed = motion.leave.transform(_reveal.value);
        return Opacity(
          opacity: 1 - revealed,
          child: ColoredBox(
            color: colors.background,
            child: Center(
              child: Opacity(
                opacity: 1 - risen,
                child: Transform.translate(
                  offset: Offset(0, -MotionScale.countRise * risen),
                  child: Transform.scale(
                    scale: 1 - (1 - MotionScale.countLeaveScale) * risen,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: Semantics(
        liveRegion: true,
        child: AnimatedSwitcher(
          duration: Duration.zero,
          reverseDuration: motion.fast,
          switchOutCurve: motion.leave,
          transitionBuilder: (child, animation) => ExcludeSemantics(
            excluding: child.key != current,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: number,
        ),
      ),
    );
  }
}
