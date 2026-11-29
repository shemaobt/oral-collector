import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/quiet_line.dart';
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
      sync.autoUploadWifiOnly &&
      switch (ref.watch(onWifiProvider).value) {
        final onWifi? => !onWifi,
        null => sync.blockReason == SyncBlockReason.wifiOnly,
      };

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

    final opens = count > 0;
    final line = QuietLine(sign: sign, text: text, fill: true, opens: opens);
    return Padding(
      padding: padding,
      child: opens ? Pressable(onTap: onOpen, child: line) : line,
    );
  }
}
