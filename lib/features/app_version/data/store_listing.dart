import 'package:flutter/foundation.dart';

Uri storeListingUri(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS => Uri.parse('https://apps.apple.com/app/id6759813650'),
  _ => Uri.parse(
    'https://play.google.com/store/apps/details?id=com.shema.oralCollector',
  ),
};
