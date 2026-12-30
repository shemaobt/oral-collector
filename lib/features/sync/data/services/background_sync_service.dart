import 'dart:async';

import 'package:flutter/widgets.dart';

const _interval = Duration(seconds: 60);

class BackgroundSyncService {
  Timer? _timer;
  AppLifecycleListener? _lifecycle;

  void askEveryMinute(VoidCallback ask) {
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) => ask());
  }

  void askNowAndEveryMinuteWhileShown(VoidCallback ask) {
    dispose();
    void begin() {
      askEveryMinute(ask);
      ask();
    }

    _lifecycle = AppLifecycleListener(
      onShow: begin,
      onHide: () => _timer?.cancel(),
    );
    if (_isShown) begin();
  }

  bool get _isShown => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    _ => false,
  };

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _lifecycle?.dispose();
    _lifecycle = null;
  }
}
