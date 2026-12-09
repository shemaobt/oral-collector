import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/errors/api_exception.dart';
import '../../data/providers.dart';
import '../../domain/repositories/stats_repository.dart';
import 'stats_state.dart';

final statsNotifierProvider = NotifierProvider<StatsNotifier, StatsState>(
  StatsNotifier.new,
);

class StatsNotifier extends Notifier<StatsState> {
  StatsRepository get _repo => ref.read(statsRepositoryProvider);

  @override
  StatsState build() => const StatsState();

  Future<void> fetchGenreStats(String projectId) async {
    state = state.answeredFor == projectId
        ? state.copyWith(isLoading: true)
        : const StatsState(isLoading: true);

    try {
      final genreStats = await _repo.fetchGenreStats(projectId);
      state = state.copyWith(
        genreStats: genreStats,
        isLoading: false,
        answeredFor: projectId,
        failed: false,
      );
    } on UnauthorizedException {
      state = state.copyWith(isLoading: false);
      // Fire-and-forget: handleUnauthorized pode propagar uma falha transitória
      // de refresh (ENG-141); aqui ela é ignorada (sessão preservada). Só
      // Exceptions, não Errors, para não mascarar bugs.
      unawaited(
        ref
            .read(authNotifierProvider.notifier)
            .handleUnauthorized()
            .catchError((_) => false, test: (e) => e is Exception),
      );
    } on Exception {
      state = state.copyWith(
        isLoading: false,
        failed: state.answeredFor != projectId,
      );
    }
  }
}
