import 'dart:async';

/// Runs an async action with at-most-one outstanding call: while a run is in
/// flight, further [run] calls collapse into one more run right after it, so
/// the last request is never lost. Errors are routed to
/// [onError] instead of becoming unhandled async errors.
///
/// Used to rate-limit fire-and-forget platform updates (foreground-service
/// notification, iOS Live Activity) driven by the 1 Hz recording ticker, so a
/// platform call slower than the tick interval can't stack.
class SingleFlightRunner {
  SingleFlightRunner(this._action, {required this.onError});

  final Future<void> Function() _action;
  final void Function(Object error, StackTrace stackTrace) onError;
  bool _inFlight = false;
  bool _pending = false;

  void run() {
    if (_inFlight) {
      _pending = true;
      return;
    }
    _inFlight = true;
    unawaited(_runOnce());
  }

  Future<void> _runOnce() async {
    try {
      await _action();
    } catch (e, st) {
      onError(e, st);
    } finally {
      _inFlight = false;
      if (_pending) {
        _pending = false;
        run();
      }
    }
  }
}
