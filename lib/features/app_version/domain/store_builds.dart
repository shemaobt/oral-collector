import 'package:flutter/foundation.dart';

@immutable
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

Uri storeListingUri(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS => Uri.parse('https://apps.apple.com/app/id6759813650'),
  _ => Uri.parse(
    'https://play.google.com/store/apps/details?id=com.shema.oralCollector',
  ),
};
