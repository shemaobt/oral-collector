import 'package:flutter/widgets.dart';

class CoveringRoutes {
  final Set<Route<dynamic>> _seen = {};

  bool noneLeftAbove(Route<dynamic> own) {
    own.navigator!.popUntil((top) {
      if (top != own) _seen.add(top);
      return true;
    });
    _seen.removeWhere(_isGone);
    return _seen.isEmpty;
  }

  static bool _isGone(Route<dynamic> route) =>
      !route.isActive &&
      (route is! TransitionRoute ||
          route.animation?.status != AnimationStatus.reverse);
}
