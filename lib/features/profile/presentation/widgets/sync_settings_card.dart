// ignore_for_file: only_kit_pieces
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/icon_box.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../../sync/presentation/notifiers/sync_state.dart';

final _storageSnapshotProvider =
    FutureProvider.autoDispose<
      ({int usedBytes, int freeBytes, int totalBytes})
    >((ref) => ref.read(syncNotifierProvider.notifier).getStorageSnapshot());

class SyncSettingsCard extends ConsumerWidget {
  const SyncSettingsCard({
    super.key,
    required this.syncState,
    required this.theme,
    required this.colors,
    required this.onAutoRemoveChanged,
    required this.onClearCache,
  });

  final SyncState syncState;
  final ThemeData theme;
  final AppColorSet colors;
  final ValueChanged<bool> onAutoRemoveChanged;
  final VoidCallback onClearCache;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RadiusScale.r16),
      ),
      child: Column(
        children: [
          SwitchListTile(
            secondary: const IconBox(icon: LucideIcons.trash2),
            title: Text(l10n.profile_autoRemove),
            subtitle: Text(l10n.profile_autoRemoveSubtitle),
            value: syncState.autoRemoveAfterUpload,
            onChanged: onAutoRemoveChanged,
          ),

          // Web has no local audio cache to clear: clearLocalCache returns
          // straight away there, so the tile could only ever report a success
          // that freed nothing — the same false reassurance ENG-407 exists to
          // remove, and on web unsent recordings are exactly what is at stake.
          if (!kIsWeb) ...[
            const Divider(height: 1),
            ListTile(
              leading: IconBox(icon: LucideIcons.eraser, color: colors.error),
              title: Text(
                l10n.profile_clearCache,
                style: theme.textTheme.bodyLarge?.copyWith(color: colors.error),
              ),
              subtitle: Text(l10n.profile_clearCacheSubtitle),
              onTap: onClearCache,
            ),
            const Divider(height: 1),
            _DeviceStorageTile(theme: theme, colors: colors),
          ],
        ],
      ),
    );
  }
}

class _DeviceStorageTile extends ConsumerWidget {
  const _DeviceStorageTile({required this.theme, required this.colors});

  final ThemeData theme;
  final AppColorSet colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshot = ref.watch(_storageSnapshotProvider);
    return ListTile(
      leading: const IconBox(icon: LucideIcons.hardDrive),
      title: Text(l10n.settings_deviceStorageTitle),
      subtitle: snapshot.when(
        data: (data) {
          final used = formatFileSize(data.usedBytes, locale: l10n.localeName);
          final free = formatFileSize(data.freeBytes, locale: l10n.localeName);
          final fillRatio = data.totalBytes > 0
              ? ((data.totalBytes - data.freeBytes) / data.totalBytes).clamp(
                  0.0,
                  1.0,
                )
              : 0.0;
          return Padding(
            padding: const EdgeInsets.only(top: SpacingScale.s8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settings_deviceStorageSubtitle(used, free)),
                const SizedBox(height: SpacingScale.s8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(RadiusScale.r4),
                  child: LinearProgressIndicator(
                    value: fillRatio,
                    backgroundColor: colors.border.withValues(alpha: 0.2),
                    color: colors.accent,
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.only(top: SpacingScale.s8),
          child: SizedBox(
            height: SpacingScale.s4,
            child: LinearProgressIndicator(),
          ),
        ),
        error: (_, _) => Text(
          '\u2014',
          style: theme.textTheme.bodySmall?.copyWith(color: colors.secondary),
        ),
      ),
    );
  }
}
