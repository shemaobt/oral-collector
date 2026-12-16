class StoreBuilds {
  const StoreBuilds({required this.newest, required this.minimum});

  final int newest;
  final int minimum;

  @override
  bool operator ==(Object other) =>
      other is StoreBuilds &&
      other.newest == newest &&
      other.minimum == minimum;

  @override
  int get hashCode => Object.hash(newest, minimum);
}

bool isBehindNewest(int build, StoreBuilds builds) =>
    build > 0 && build < builds.newest;

bool isBelowMinimum(int build, StoreBuilds builds) =>
    build > 0 && build < builds.minimum;
