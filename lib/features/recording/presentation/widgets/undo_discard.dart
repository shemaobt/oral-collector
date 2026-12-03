import 'dart:async';
import 'dart:io';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../shared/widgets/quick_notice.dart';

typedef KeptForLater = ({
  bool Function(String sessionId) holds,
  void Function() show,
});

Future<void> undoDiscard({
  required QuickNotice notice,
  required AppLocalizations l10n,
  required ErrorReporter reporter,
  required List<String> sessionIds,
  required Future<bool> Function(String sessionId) giveBack,
  KeptForLater? kept,
}) async {
  final failed = <String>[];
  for (final sessionId in sessionIds) {
    void report(Object error, StackTrace stack) =>
        reporter.reportError(error, stack, context: {'sessionId': sessionId});
    (Object, StackTrace)? thrown;
    try {
      if (await giveBack(sessionId)) continue;
    } on FileSystemException catch (e, st) {
      thrown = (e, st);
    } on FormatException catch (e, st) {
      thrown = (e, st);
    }
    if (thrown case (final error, final stack)) report(error, stack);
    if (kept != null && kept.holds(sessionId)) {
      notice.show(
        l10n.common_undoKept,
        action: QuickNoticeAction(l10n.recording_seeKept, kept.show),
      );
      continue;
    }
    failed.add(sessionId);
    if (thrown == null) {
      report(StateError('could not undo a discard'), StackTrace.current);
    }
  }
  if (failed.isEmpty) return;
  notice.show(
    l10n.common_undoFailed,
    tone: QuickNoticeTone.failed,
    action: QuickNoticeAction(
      l10n.common_retry,
      () => unawaited(
        undoDiscard(
          notice: notice,
          l10n: l10n,
          reporter: reporter,
          sessionIds: failed,
          giveBack: giveBack,
          kept: kept,
        ),
      ),
    ),
  );
}
