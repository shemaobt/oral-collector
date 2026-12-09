import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../project/presentation/notifiers/project_stats_provider.dart';
import '../../../project/presentation/notifiers/stats_notifier.dart';
import '../../../recording/data/providers.dart';
import '../../../recording/domain/entities/classification.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../../recording/presentation/notifiers/stopped_web_sends_provider.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import 'home_state.dart';

final homeNotifierProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);

class HomeNotifier extends Notifier<HomeState> {
  int _localOnlyCount = 0;
  double _localOnlyDuration = 0;
  Map<String, double> _unsentSecondsByGenre = const {};
  int _localUnclassifiedCount = 0;
  int _localIncompleteCount = 0;
  List<String> _notSentIds = const [];
  int _notFinishedCount = 0;
  int _fetchGeneration = 0;
  ProviderSubscription<Object?>? _projectStats;

  @override
  HomeState build() {
    ref.listen(syncNotifierProvider.select((s) => s.lastSyncAt), (_, _) {
      final projectId = ref.read(projectNotifierProvider).activeProject?.id;
      if (projectId == null) return;
      unawaited(_refreshAfterSync(projectId));
    });
    ref.listen(authNotifierProvider.select((s) => s.currentUser?.id), (_, _) {
      unawaited(_loadLocalStats());
    });
    ref.listen(
      projectNotifierProvider.select((s) => s.activeProject?.id),
      (_, projectId) {
        _projectStats?.close();
        _projectStats = projectId == null
            ? null
            : ref.listen(projectStatsProvider(projectId), (_, _) {
                computeTotals();
              });
      },
      fireImmediately: true,
    );
    ref.listen(stoppedWebSendsProvider, (_, sends) {
      _notFinishedCount = sends.length;
      computeTotals();
    });
    ref.onDispose(() => _projectStats?.close());
    return const HomeState();
  }

  Future<void> _refreshAfterSync(String projectId) async {
    await _loadLocalStats();
    await ref.read(statsNotifierProvider.notifier).fetchGenreStats(projectId);
    computeTotals();
  }

  Future<void> refreshAll() async {
    state = state.copyWith(isRefreshing: true);
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId != null) ref.invalidate(projectStatsProvider(projectId));
    await _loadLocalStats();
    state = state.copyWith(isRefreshing: false);
  }

  Future<void> _loadLocalStats() async {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId == null) return;

    final generation = ++_fetchGeneration;
    _localOnlyCount = 0;
    _localOnlyDuration = 0;
    _unsentSecondsByGenre = const {};
    _localUnclassifiedCount = 0;
    _localIncompleteCount = 0;
    _notSentIds = const [];
    _notFinishedCount = 0;

    final userId = ref.read(authNotifierProvider).currentUser?.id;
    if (userId == null) {
      computeTotals();
      return;
    }

    final repo = ref.read(localRecordingRepositoryProvider);
    if (ref.read(isWebPlatformProvider)) {
      await ref.read(webSendRowsProvider.future);
      if (generation != _fetchGeneration) return;
      _notFinishedCount = ref.read(stoppedWebSendsProvider).length;
    } else {
      final (localOnly, byGenre, unclassified, incomplete, notSent) = await (
        repo.getLocalOnlyStats(projectId, userId),
        repo.getLocalOnlySecondsByGenre(projectId, userId),
        repo.getLocalUnclassifiedStats(projectId, userId),
        repo.countLocalNeedingDetails(projectId, userId),
        repo.getStoppedUploadIds(projectId, userId),
      ).wait;
      if (generation != _fetchGeneration) return;
      _localOnlyCount = localOnly.count;
      _localOnlyDuration = localOnly.durationSeconds;
      _unsentSecondsByGenre = byGenre;
      _localUnclassifiedCount = unclassified.count;
      _localIncompleteCount = incomplete;
      _notSentIds = notSent;
    }

    computeTotals();
  }

  void computeTotals() {
    // Two addends that cannot overlap: what only this device holds, plus what
    // the server reports. See ENG-355.
    int recordings = _localOnlyCount;
    double duration = _localOnlyDuration;
    final genreStats = ref.read(statsNotifierProvider).genreStats;
    for (final stat in genreStats.values) {
      recordings += stat.recordingCount;
      duration += stat.totalDurationSeconds;
    }
    final serverUnclassified =
        genreStats[kUnclassifiedGenreId]?.recordingCount ?? 0;
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    final serverIncomplete = projectId == null
        ? 0
        : ref
                  .read(projectStatsProvider(projectId))
                  .valueOrNull
                  ?.recordingsWithReviewFlags ??
              0;
    state = state.copyWith(
      incompleteCount: _localIncompleteCount + serverIncomplete,
      notSentIds: _notSentIds,
      notFinishedCount: _notFinishedCount,
      totalRecordings: recordings,
      totalDuration: duration,
      unsentSecondsByGenre: _unsentSecondsByGenre,
      unclassifiedCount: _localUnclassifiedCount + serverUnclassified,
    );
  }
}
