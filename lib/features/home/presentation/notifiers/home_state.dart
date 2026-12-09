class HomeState {
  final bool isRefreshing;
  final int totalRecordings;
  final double totalDuration;
  final Map<String, double> unsentSecondsByGenre;
  final int unclassifiedCount;
  final int incompleteCount;
  final List<String> notSentIds;
  final int notFinishedCount;

  int get notSentCount => notSentIds.length;

  const HomeState({
    this.isRefreshing = false,
    this.totalRecordings = 0,
    this.totalDuration = 0.0,
    this.unsentSecondsByGenre = const {},
    this.unclassifiedCount = 0,
    this.incompleteCount = 0,
    this.notSentIds = const [],
    this.notFinishedCount = 0,
  });

  HomeState copyWith({
    bool? isRefreshing,
    int? totalRecordings,
    double? totalDuration,
    Map<String, double>? unsentSecondsByGenre,
    int? unclassifiedCount,
    int? incompleteCount,
    List<String>? notSentIds,
    int? notFinishedCount,
  }) {
    return HomeState(
      isRefreshing: isRefreshing ?? this.isRefreshing,
      totalRecordings: totalRecordings ?? this.totalRecordings,
      totalDuration: totalDuration ?? this.totalDuration,
      unsentSecondsByGenre: unsentSecondsByGenre ?? this.unsentSecondsByGenre,
      unclassifiedCount: unclassifiedCount ?? this.unclassifiedCount,
      incompleteCount: incompleteCount ?? this.incompleteCount,
      notSentIds: notSentIds ?? this.notSentIds,
      notFinishedCount: notFinishedCount ?? this.notFinishedCount,
    );
  }
}
