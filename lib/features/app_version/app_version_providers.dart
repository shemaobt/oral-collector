import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/env.dart';
import '../../core/providers/http_client_provider.dart';
import '../recording/presentation/notifiers/recording_session_notifier.dart';
import 'data/store_builds_source.dart';
import 'domain/store_builds.dart';

final appBuildProvider = Provider<int>((_) => Env.appBuild);

final storeBuildsProvider = FutureProvider<StoreBuilds?>((ref) async {
  if (ref.watch(isWebPlatformProvider) || ref.watch(appBuildProvider) == 0) {
    return null;
  }
  return fetchStoreBuilds(
    ref.watch(httpClientProvider),
    Env.backendUrl,
    defaultTargetPlatform,
  );
});
