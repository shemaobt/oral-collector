import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/context_tokens.dart';
import 'brush_sign.dart';
import 'screen_tip/covering_routes.dart';
import 'screen_tip/tip_route.dart';

class ScreenTip extends StatefulWidget {
  const ScreenTip({
    super.key,
    required this.due,
    required this.sign,
    required this.title,
    required this.message,
    required this.button,
    required this.onClosed,
    this.round = false,
    required this.child,
  });

  final bool due;
  final Sign sign;
  final String title;
  final String message;
  final String button;
  final VoidCallback onClosed;
  final bool round;
  final Widget child;

  @override
  State<ScreenTip> createState() => _ScreenTipState();
}

class _ScreenTipState extends State<ScreenTip> {
  final _covering = CoveringRoutes();
  TipRoute? _route;
  bool _watching = false;
  bool _closed = false;

  @override
  void didUpdateWidget(ScreenTip old) {
    super.didUpdateWidget(old);
    if (widget.due) return;
    _closed = false;
    _withdraw();
  }

  @override
  void dispose() {
    _withdraw();
    super.dispose();
  }

  void _withdraw() {
    final route = _route;
    _route = null;
    if (route != null && route.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator!.removeRoute(route);
      });
    }
  }

  void _watch() {
    if (_watching) return;
    _watching = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (!mounted || !widget.due || _closed) return;
      final route = _route;
      if (route != null) {
        route.follow(_targetRect());
        _watch();
        return;
      }
      _openWhenClear();
      _watch();
    });
  }

  Rect? _targetRect() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  bool get _isFading {
    var fading = false;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      fading = widget is FadeTransition && widget.opacity.value < 1;
      return !fading;
    });
    return fading;
  }

  bool get _isInFront {
    var clear = TickerMode.valuesOf(context).enabled && !_isFading;
    BuildContext inside = context;
    for (var route = ModalRoute.of(inside); route != null;) {
      final uncovered = _covering.noneLeftAbove(route);
      clear =
          clear &&
          uncovered &&
          route.isCurrent &&
          route.animation?.isAnimating != true &&
          route.secondaryAnimation?.isAnimating != true;
      inside = route.navigator!.context;
      route = ModalRoute.of(inside);
    }
    return clear;
  }

  bool _isWhole(Rect target) {
    final media = MediaQuery.of(context);
    final screen = media.viewPadding.deflateRect(Offset.zero & media.size);
    return !target.isEmpty && screen.intersect(target) == target;
  }

  void _openWhenClear() {
    final target = _targetRect();
    if (target == null || !_isInFront || !_isWhole(target)) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = TipRoute(
      round: widget.round,
      sign: widget.sign,
      title: widget.title,
      message: widget.message,
      button: widget.button,
      target: target,
      motion: context.motion,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      routerDelegate: GoRouter.maybeOf(context)?.routerDelegate,
    );
    _route = route;
    navigator.push(route).then((_) {
      if (_route != route) return;
      _route = null;
      if (!route.wasRead) return;
      _closed = true;
      widget.onClosed();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.due && !_closed) _watch();
    return widget.child;
  }
}
