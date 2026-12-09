import 'package:flutter/widgets.dart';

import '../../../core/theme/context_tokens.dart';

class SliverTabFade extends StatefulWidget {
  const SliverTabFade({super.key, required this.tab, required this.sliver});

  final Object tab;
  final Widget sliver;

  @override
  State<SliverTabFade> createState() => _SliverTabFadeState();
}

class _SliverTabFadeState extends State<SliverTabFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Widget? _leaving;
  double _split = 0;
  Animation<double> _leaveOpacity = kAlwaysCompleteAnimation;
  Animation<double> _enterOpacity = kAlwaysCompleteAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, value: 1)
      ..addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(SliverTabFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tab == oldWidget.tab) return;
    final motion = context.motion;
    final inLeave = _controller.isAnimating && _controller.value < _split;
    if (motion.still) {
      _controller.value = 1;
      _leaving = null;
      _enterOpacity = kAlwaysCompleteAnimation;
    } else if (!inLeave) {
      _leaving = oldWidget.sliver;
      _controller.duration = motion.fast + motion.base;
      _split =
          motion.fast.inMicroseconds / _controller.duration!.inMicroseconds;
      _leaveOpacity = _controller
          .drive(CurveTween(curve: Interval(0, _split, curve: motion.leave)))
          .drive(Tween(begin: 1, end: 0));
      _enterOpacity = _controller.drive(
        CurveTween(curve: Interval(_split, 1, curve: motion.enter)),
      );
      _controller.forward(from: 0);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      setState(() => _leaving = null);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final leaving = _leaving;
        if (leaving != null && _controller.value < _split) {
          return SliverIgnorePointer(
            sliver: SliverFadeTransition(
              opacity: _leaveOpacity,
              sliver: leaving,
            ),
          );
        }
        return SliverFadeTransition(
          opacity: _enterOpacity,
          sliver: widget.sliver,
        );
      },
    );
  }
}
