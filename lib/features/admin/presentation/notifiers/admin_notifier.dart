import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/util/bounded_concurrency.dart';
import '../../data/providers.dart';
import '../../domain/repositories/admin_repository.dart';
import 'admin_state.dart';

final adminNotifierProvider = NotifierProvider<AdminNotifier, AdminState>(
  AdminNotifier.new,
);

class AdminNotifier extends Notifier<AdminState> {
  AdminRepository get _repo => ref.read(adminRepositoryProvider);

  @override
  AdminState build() => const AdminState();

  Future<void> fetchAll() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final (stats, projects, cleaningQueue) = await (
      _guarded(_repo.fetchStats()),
      _guarded(_repo.fetchAllProjects()),
      _guarded(_repo.fetchCleaningQueue()),
    ).wait;

    state = AdminState(
      stats: stats ?? state.stats,
      projects: projects ?? state.projects,
      cleaningQueue: cleaningQueue ?? state.cleaningQueue,
      isLoading: false,
      failedParts: {
        if (stats == null) AdminPart.stats,
        if (projects == null) AdminPart.projects,
        if (cleaningQueue == null) AdminPart.cleaningQueue,
      },
    );
  }

  Future<void> refreshCleaningQueue() async {
    try {
      final queue = await _repo.fetchCleaningQueue();
      state = state.copyWith(cleaningQueue: queue);
    } on Exception catch (e, st) {
      _reportUnexpected(e, st);
      state = state.copyWith(error: e);
    }
  }

  Future<bool> triggerClean(String recordingId) async {
    try {
      await _repo.triggerClean(recordingId);
      await refreshCleaningQueue();
      return true;
    } on Exception catch (e, st) {
      _reportUnexpected(e, st);
      state = state.copyWith(error: e);
      return false;
    }
  }

  static const _batchCleanConcurrency = 6;

  Future<int> triggerBatchClean(List<String> recordingIds) async {
    final outcomes = await mapBounded<String, bool>(
      recordingIds,
      _batchCleanConcurrency,
      (id) async {
        try {
          await _repo.triggerClean(id);
          return true;
        } on Exception {
          return false;
        }
      },
    );
    final successCount = outcomes.where((ok) => ok).length;
    await refreshCleaningQueue();
    return successCount;
  }

  // Degrades a failed slot to null so one failing fetch doesn't drop the other
  // two, while still reporting it to telemetry with its stack.
  Future<T?> _guarded<T>(Future<T> future) =>
      future.then<T?>((v) => v).catchError((Object e, StackTrace st) {
        _reportUnexpected(e, st);
        return null;
      });

  void _reportUnexpected(Object error, StackTrace stackTrace) {
    // 401 é sessão expirada esperada (tratada por refresh/login alhures);
    // só erros inesperados vão à telemetria.
    if (error is UnauthorizedException) return;
    ref.read(errorReporterProvider).reportError(error, stackTrace);
  }
}
