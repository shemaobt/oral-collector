import '../../domain/entities/stats.dart';

class StatsState {
  final Map<String, GenreStat> genreStats;
  final bool isLoading;
  final String? answeredFor;

  const StatsState({
    this.genreStats = const {},
    this.isLoading = false,
    this.answeredFor,
  });

  StatsState copyWith({
    Map<String, GenreStat>? genreStats,
    bool? isLoading,
    String? answeredFor,
  }) {
    return StatsState(
      genreStats: genreStats ?? this.genreStats,
      isLoading: isLoading ?? this.isLoading,
      answeredFor: answeredFor ?? this.answeredFor,
    );
  }
}
