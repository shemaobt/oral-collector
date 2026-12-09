import 'dart:async';
import 'dart:convert';

import 'error_reporter.dart';

typedef ErrorReportSender = Future<Object?> Function(Map<String, Object?> body);

class ApiErrorReporter extends NoopErrorReporter {
  static const _repeatWindow = Duration(minutes: 1);

  final ErrorReportSender send;
  final bool Function() isSignedIn;
  final Future<bool> Function() isOnline;
  final DateTime Function() now;
  final bool Function() isDebugBuild;
  final String appVersion;
  final String platform;
  final String platformVersion;
  final _lastSent = <String, DateTime>{};

  ApiErrorReporter({
    required this.send,
    required this.isSignedIn,
    required this.isOnline,
    required this.now,
    required this.isDebugBuild,
    required this.appVersion,
    required this.platform,
    required this.platformVersion,
  });

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) {
    if (level != ErrorLevel.error && level != ErrorLevel.fatal) return;
    unawaited(_deliver(error, stackTrace, level == ErrorLevel.fatal));
  }

  Future<void> _deliver(
    Object error,
    StackTrace? stackTrace,
    bool fatal,
  ) async {
    try {
      if (isDebugBuild() || !isSignedIn()) return;
      final type = '${error.runtimeType}';
      final message = _clean(error.toString(), 500);
      if (!await isOnline()) return;
      if (_repeatedRecently('$type|$message')) return;
      await send(
        _body(type, message, _clean('${stackTrace ?? ''}', 8000), fatal),
      );
    } catch (_) {}
  }

  bool _repeatedRecently(String key) {
    final at = now();
    _lastSent.removeWhere((_, sent) => at.difference(sent) >= _repeatWindow);
    return _lastSent.putIfAbsent(key, () => at) != at;
  }

  static final _secrets = <(RegExp, String)>[
    (RegExp(r'Bearer\s+\S+'), 'Bearer [token]'),
    (
      RegExp(
        '(?<!\\w)(\\w*(?:token|password|secret)\\w*["\']?\\s*[:=]\\s*["\']?)[^\\s"\',}&]+',
        caseSensitive: false,
      ),
      r'$1[redacted]',
    ),
    (RegExp(r'(?<![\w-])eyJ[\w-]+(?:\.[\w-]+){0,2}'), '[token]'),
    (RegExp(r'(?<![\w.+-])[\w.+-]+@[\w.-]*'), '[email]'),
  ];

  String _clean(String text, int limit) {
    String cut(String t) => t.length <= limit ? t : t.substring(0, limit);
    return cut(_secrets.fold(cut(text), (t, r) => t.replaceAll(r.$1, r.$2)));
  }

  Map<String, Object?> _body(
    String type,
    String message,
    String stack,
    bool fatal,
  ) {
    Map<String, Object?> build(String stack) => {
      'app': 'oral-collector',
      'app_version': appVersion,
      'platform': platform,
      'platform_version': platformVersion,
      'error_type': type,
      'message': message,
      'stack': stack,
      'fatal': fatal,
      'occurred_at': now().toUtc().toIso8601String(),
    };

    var body = build(stack);
    while (stack.isNotEmpty && utf8.encode(jsonEncode(body)).length > 16384) {
      stack = stack.substring(0, stack.length ~/ 2);
      body = build(stack);
    }
    return body;
  }
}
