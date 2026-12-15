import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/context_tokens.dart';
import 'brush_number.dart';

class RecordingCountdown extends StatefulWidget {
  const RecordingCountdown({
    super.key,
    required this.onStart,
    required this.onGone,
  });

  final VoidCallback onStart;
  final VoidCallback onGone;

  @override
  State<RecordingCountdown> createState() => _RecordingCountdownState();
}

class _RecordingCountdownState extends State<RecordingCountdown>
    with SingleTickerProviderStateMixin {
  static const _second = Duration(seconds: 1);
  static const _numberHeight = 240.0;

  late final AnimationController _leave = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onGone();
    });
  late Timer _tick;
  int _number = 3;

  @override
  void initState() {
    super.initState();
    _tick = Timer(_second, _next);
  }

  void _next() {
    if (_number == 1) {
      widget.onStart();
      _leave.duration = context.motion.slow;
      unawaited(_leave.forward());
      return;
    }
    setState(() => _number--);
    _tick = Timer(_second, _next);
  }

  @override
  void dispose() {
    _tick.cancel();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final motion = context.motion;
    final number = BrushNumber(
      '$_number',
      key: ValueKey(_number),
      height: _numberHeight,
      color: colors.count,
    );
    return AnimatedBuilder(
      animation: _leave,
      builder: (context, child) {
        final gone = motion.leave.transform(_leave.value);
        return Opacity(
          opacity: 1 - gone,
          child: ColoredBox(
            color: colors.background,
            child: Center(
              child: Transform.translate(
                offset: Offset(0, -motion.rise * gone),
                child: child,
              ),
            ),
          ),
        );
      },
      child: Semantics(
        liveRegion: true,
        child: AnimatedSwitcher(
          duration: motion.base,
          reverseDuration: motion.fast,
          switchInCurve: motion.enter,
          switchOutCurve: motion.leave,
          transitionBuilder: (child, animation) => child.key == number.key
              ? FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.6, end: 1.0).animate(animation),
                    child: child,
                  ),
                )
              : FadeTransition(opacity: animation, child: child),
          child: number,
        ),
      ),
    );
  }
}
