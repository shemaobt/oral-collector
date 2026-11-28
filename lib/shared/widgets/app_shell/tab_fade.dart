import 'package:flutter/widgets.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/context_tokens.dart';

class TabFade extends StatefulWidget {
  const TabFade({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<TabFade> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int? _leaving;
  double _split = 0;
  Animation<double>? _leaveOpacity;
  Animation<double>? _leaveScale;
  Animation<double>? _enterOpacity;
  Animation<double>? _enterScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, value: 1)
      ..addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(TabFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex == oldWidget.currentIndex) return;
    final motion = context.motion;
    final inLeave = _controller.isAnimating && _controller.value < _split;
    if (motion.still || widget.currentIndex == _leaving) {
      _cut();
    } else if (inLeave) {
      return;
    } else if (_controller.isAnimating) {
      _leaving = null;
      _controller.forward(from: _split);
    } else {
      _leaving = oldWidget.currentIndex;
      _prepare(motion);
      _controller.forward(from: 0);
    }
  }

  void _prepare(AppMotion motion) {
    _controller.duration = motion.fast + motion.base;
    _split = motion.fast.inMicroseconds / _controller.duration!.inMicroseconds;
    final leave = _controller.drive(
      CurveTween(curve: Interval(0, _split, curve: motion.leave)),
    );
    final enter = _controller.drive(
      CurveTween(curve: Interval(_split, 1, curve: motion.enter)),
    );
    _leaveOpacity = leave.drive(Tween(begin: 1, end: 0));
    _leaveScale = leave.drive(Tween(begin: 1, end: MotionScale.tabLeaveScale));
    _enterOpacity = enter;
    _enterScale = enter.drive(Tween(begin: MotionScale.tabEnterScale, end: 1));
  }

  void _cut() {
    _controller.value = 1;
    _leaving = null;
    _enterOpacity = null;
    _enterScale = null;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _leaving != null) {
      setState(() => _leaving = null);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _branch(int index, Widget child) {
    final shown = index == widget.currentIndex;
    final leaving = index == _leaving;
    return Offstage(
      offstage: !shown && !leaving,
      child: TickerMode(
        enabled: shown,
        child: ExcludeFocus(
          excluding: !shown,
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, child) => IgnorePointer(
              ignoring: !shown || _controller.value < _split,
              child: child,
            ),
            child: FadeTransition(
              opacity:
                  (leaving ? _leaveOpacity : _enterOpacity) ??
                  kAlwaysCompleteAnimation,
              child: ScaleTransition(
                scale:
                    (leaving ? _leaveScale : _enterScale) ??
                    kAlwaysCompleteAnimation,
                child: RepaintBoundary(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _branch(i, widget.children[i]),
      ],
    );
  }
}
