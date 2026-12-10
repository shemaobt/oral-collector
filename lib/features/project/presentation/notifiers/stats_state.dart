import '../../domain/entities/stats.dart';

class StatsState {
  final Map<String, GenreStat> genreStats;
  final bool isLoading;
  final String? answeredFor;
  final bool failed;

  const StatsState({
    this.genreStats = const {},
    this.isLoading = false,
    this.answeredFor,
    this.failed = false,
  });

  StatsState copyWith({
    Map<String, GenreStat>? genreStats,
    bool? isLoading,
    String? answeredFor,
    bool? failed,
  }) {
    return StatsState(
      genreStats: genreStats ?? this.genreStats,
      isLoading: isLoading ?? this.isLoading,
      answeredFor: answeredFor ?? this.answeredFor,
      failed: failed ?? this.failed,
    );
  }
}
