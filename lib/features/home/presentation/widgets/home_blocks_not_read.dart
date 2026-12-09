import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../project/presentation/notifiers/stats_notifier.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../notifiers/latest_recordings_provider.dart';
import 'home_not_loaded.dart';

class HomeBlocksNotRead extends ConsumerWidget {
  const HomeBlocksNotRead({
    super.key,
    required this.projectId,
    required this.padding,
    required this.onRetry,
  });

  final String projectId;
  final EdgeInsetsGeometry padding;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(syncNotifierProvider.select((s) => s.isOnline));
    final stats = ref.watch(statsNotifierProvider);
    final latest = ref.watch(latestRecordingsProvider);
    final hoursNotRead =
        stats.failed && !stats.isLoading && stats.answeredFor != projectId;
    final latestNotRead =
        latest.hasError &&
        !latest.isLoading &&
        (latest.valueOrNull ?? const []).isEmpty;
    if (!online || !(hoursNotRead || latestNotRead)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: padding,
      child: HomeNotLoaded(onRetry: onRetry),
    );
  }
}
