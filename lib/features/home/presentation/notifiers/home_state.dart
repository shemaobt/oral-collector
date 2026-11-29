enum GreetingPeriod { morning, afternoon, evening }

class HomeState {
  final GreetingPeriod greeting;
  final bool isRefreshing;
  final int totalRecordings;
  final double totalDuration;
  final int unclassifiedCount;
  final int incompleteCount;
  final List<String> notSentIds;

  int get notSentCount => notSentIds.length;

  const HomeState({
    this.greeting = GreetingPeriod.morning,
    this.isRefreshing = false,
    this.totalRecordings = 0,
    this.totalDuration = 0.0,
    this.unclassifiedCount = 0,
    this.incompleteCount = 0,
    this.notSentIds = const [],
  });

  HomeState copyWith({
    GreetingPeriod? greeting,
    bool? isRefreshing,
    int? totalRecordings,
    double? totalDuration,
    int? unclassifiedCount,
    int? incompleteCount,
    List<String>? notSentIds,
  }) {
    return HomeState(
      greeting: greeting ?? this.greeting,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      totalRecordings: totalRecordings ?? this.totalRecordings,
      totalDuration: totalDuration ?? this.totalDuration,
      unclassifiedCount: unclassifiedCount ?? this.unclassifiedCount,
      incompleteCount: incompleteCount ?? this.incompleteCount,
      notSentIds: notSentIds ?? this.notSentIds,
    );
  }
}
