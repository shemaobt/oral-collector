import 'dart:async';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../shared/widgets/quick_notice.dart';

Future<void> undoDiscard({
  required QuickNotice notice,
  required AppLocalizations l10n,
  required ErrorReporter reporter,
  required List<String> sessionIds,
  required Future<bool> Function(String sessionId) giveBack,
}) async {
  final failed = <String>[];
  for (final sessionId in sessionIds) {
    if (await giveBack(sessionId)) continue;
    failed.add(sessionId);
    reporter.reportError(
      StateError('could not undo a discard'),
      StackTrace.current,
      context: {'sessionId': sessionId},
    );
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
        ),
      ),
    ),
  );
}
