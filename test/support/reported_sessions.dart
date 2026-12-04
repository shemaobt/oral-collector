import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';

class ReportedSessions extends Fake implements ErrorReporter {
  final ids = <Object?>[];
  final errors = <Object>[];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) {
    errors.add(error);
    ids.add(context?['sessionId']);
  }
}
