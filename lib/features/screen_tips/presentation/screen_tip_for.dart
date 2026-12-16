import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/screen_tip.dart';
import '../../app_version/app_version_providers.dart';
import '../../app_version/domain/store_builds.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import 'seen_tips_notifier.dart';

class ScreenTipFor extends ConsumerWidget {
  const ScreenTipFor({
    super.key,
    required this.tip,
    required this.sign,
    required this.title,
    required this.message,
    this.enabled = true,
    required this.child,
  });

  final TipPlace tip;
  final Sign sign;
  final String title;
  final String message;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ScreenTip(
      due: _isDue(ref),
      round: tip == TipPlace.home,
      sign: sign,
      title: title,
      message: message,
      button: l10n.storyteller_gotIt,
      onClosed: () => ref.read(seenTipsProvider.notifier).markSeen(tip),
      child: child,
    );
  }

  bool _isDue(WidgetRef ref) {
    final seen = ref.watch(seenTipsProvider);
    if (!enabled || seen == null || seen.contains(tip.key)) return false;
    if (ref.watch(isWebPlatformProvider)) return false;
    final store = ref.watch(storeBuildsProvider);
    if (store.isLoading) return false;
    final builds = store.valueOrNull;
    if (builds != null && isBelowMinimum(ref.watch(appBuildProvider), builds)) {
      return false;
    }
    final busy = ref.watch(
      recordingSessionNotifierProvider.select(
        (s) => s.isInProgress || s.isFinalizing,
      ),
    );
    return !busy && !ref.watch(countCoverProvider);
  }
}
