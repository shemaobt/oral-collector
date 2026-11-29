import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../sync/data/providers.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../../sync/presentation/notifiers/sync_state.dart';

class InternetLine extends ConsumerWidget {
  const InternetLine({
    super.key,
    required this.onOpen,
    this.padding = EdgeInsets.zero,
  });

  final VoidCallback onOpen;
  final EdgeInsetsGeometry padding;

  bool _heldForWifi(SyncState sync, WidgetRef ref) =>
      sync.blockReason == SyncBlockReason.wifiOnly ||
      (sync.autoUploadWifiOnly && ref.watch(onWifiProvider).value == false);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sync = ref.watch(syncNotifierProvider);
    final count = sync.pendingUploadCount;
    final (sign, text) = switch (sync.isOnline) {
      false when count == 0 => (Sign.offline, l10n.home_offline),
      false => (Sign.offline, l10n.home_waitingInternet(count)),
      true when count > 0 && _heldForWifi(sync, ref) => (
        Sign.up,
        l10n.home_waitingWifi(count),
      ),
      true => (null, null),
    };
    if (sign == null || text == null) return const SizedBox.shrink();

    final muted = AppColors.of(context).secondary;
    final opens = count > 0;
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            BrushSign(sign, size: 18, color: muted),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: muted,
                ),
              ),
            ),
            if (opens) ...[
              const SizedBox(width: 10),
              BrushSign(Sign.next, size: 14, color: muted),
            ],
          ],
        ),
      ),
    );
    return Padding(
      padding: padding,
      child: opens ? Pressable(onTap: onOpen, child: line) : line,
    );
  }
}
