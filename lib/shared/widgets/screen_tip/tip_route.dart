import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../app_question.dart';
import '../brush_sign.dart';
import 'screen_tip_layer.dart';

class TipRoute extends PopupRoute<void> with LeavesWithItsPage<void> {
  TipRoute({
    required this.round,
    required this.sign,
    required this.title,
    required this.message,
    required this.button,
    required Rect target,
    required this.motion,
    required this.themes,
    required this.barrierLabel,
    required this.routerDelegate,
  }) : _target = ValueNotifier(target);

  final bool round;
  final Sign sign;
  final String title;
  final String message;
  final String button;
  final ValueNotifier<Rect> _target;
  final AppMotion motion;
  final CapturedThemes themes;
  @override
  final GoRouterDelegate? routerDelegate;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => motion.slow;

  @override
  Duration get reverseTransitionDuration => motion.fast;

  bool get wasRead => _read;
  bool _read = false;

  @override
  bool didPop(void result) {
    _read = true;
    return super.didPop(result);
  }

  void follow(Rect? target) {
    if (target != null) _target.value = target;
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(
    Semantics(
      scopesRoute: true,
      namesRoute: true,
      label: title,
      explicitChildNodes: true,
      child: ValueListenableBuilder(
        valueListenable: _target,
        builder: (context, target, _) => ScreenTipLayer(
          target: target,
          animation: animation,
          round: round,
          sign: sign,
          title: title,
          message: message,
          button: button,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    ),
  );
}
