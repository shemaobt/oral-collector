import 'dart:async';
import 'dart:convert';

import 'error_reporter.dart';

typedef ErrorReportSender = Future<void> Function(Map<String, Object?> body);

class ApiErrorReporter extends NoopErrorReporter {
  static const _messageLimit = 500;
  static const _stackLimit = 8000;
  static const _bodyLimitBytes = 16384;
  static const _repeatWindow = Duration(minutes: 1);

  final ErrorReportSender send;
  final bool Function() isSignedIn;
  final Future<bool> Function() isOnline;
  final String? Function() signedInEmail;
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
    required this.signedInEmail,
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
      final type = error.runtimeType.toString();
      final message = _clean(error.toString(), _messageLimit);
      if (!await isOnline()) return;
      if (_repeatedRecently('$type|$message')) return;
      await send(
        _body(
          type: type,
          message: message,
          stack: _clean(stackTrace?.toString() ?? '', _stackLimit),
          fatal: fatal,
        ),
      );
    } catch (_) {
      return;
    }
  }

  bool _repeatedRecently(String key) {
    final at = now();
    _lastSent.removeWhere((_, sent) => at.difference(sent) >= _repeatWindow);
    if (_lastSent.containsKey(key)) return true;
    _lastSent[key] = at;
    return false;
  }

  String _clean(String text, int limit) {
    final email = signedInEmail();
    var cleaned = text.replaceAll(RegExp(r'Bearer\s+\S+'), 'Bearer [token]');
    if (email != null && email.isNotEmpty) {
      cleaned = cleaned.replaceAll(email, '[email]');
    }
    return cleaned.length <= limit ? cleaned : cleaned.substring(0, limit);
  }

  Map<String, Object?> _body({
    required String type,
    required String message,
    required String stack,
    required bool fatal,
  }) {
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
    while (stack.isNotEmpty &&
        utf8.encode(jsonEncode(body)).length > _bodyLimitBytes) {
      stack = stack.substring(0, stack.length ~/ 2);
      body = build(stack);
    }
    return body;
  }
}
