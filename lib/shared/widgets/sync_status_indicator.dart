import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sync/presentation/notifiers/sync_notifier.dart';
import '../../l10n/app_localizations.dart';
import '../utils/sync_now.dart';
import 'brush_sign.dart';
import 'quiet_line.dart';

class SyncStatusIndicator extends ConsumerWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final syncState = ref.watch(syncNotifierProvider);

    if (syncState.uploadingId != null || syncState.pendingCount == 0) {
      return const SizedBox.shrink();
    }

    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => syncNowWithFeedback(context, ref),
        child: QuietLine(
          sign: Sign.offline,
          text: l10n.sync_pending(syncState.pendingCount),
        ),
      ),
    );
  }
}
