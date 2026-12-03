import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../notifiers/recording_session_notifier.dart';

bool refusedWhileRecording(BuildContext context, WidgetRef ref) {
  if (!ref.read(recordingSessionNotifierProvider).isInProgress) return false;
  showFinishRecordingFirst(
    GoRouter.of(context),
    ProviderScope.containerOf(context, listen: false).read,
  );
  return true;
}

void showFinishRecordingFirst(
  GoRouter router,
  T Function<T>(ProviderListenable<T>) read,
) {
  final overlay = router.routerDelegate.navigatorKey.currentState!.overlay!;
  final l10n = AppLocalizations.of(overlay.context);
  quickNoticeOn(overlay).show(
    l10n.recording_finishFirst,
    sign: Sign.mic,
    key: #finishRecordingFirst,
    action: QuickNoticeAction(l10n.recording_finalizationErrorBack, () {
      if (!read(recordingSessionNotifierProvider).isInProgress) return;
      if (read(isWebPlatformProvider)) return router.go('/record');
      unawaited(router.push<void>('/record-flow'));
    }),
  );
}
