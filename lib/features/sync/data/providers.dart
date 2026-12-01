import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_notifier.dart';
import '../../../core/network/authenticated_client.dart';
import '../../recording/data/providers.dart';
import '../../storyteller/data/providers.dart';
import '../domain/repositories/connectivity_service.dart';
import '../domain/repositories/sync_engine.dart';
import 'repositories/connectivity_service.dart';
import 'repositories/sync_engine.dart';
import 'services/background_sync_service.dart';
import 'services/upload_downloader.dart';
import 'services/upload_foreground_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>(
  (_) => ConnectivityServiceImpl(),
);

final onWifiProvider = StreamProvider<bool>((ref) async* {
  final connectivity = ref.watch(connectivityServiceProvider);
  yield await connectivity.isOnWifi;
  await for (final _ in connectivity.onConnectivityChanged) {
    yield await connectivity.isOnWifi;
  }
});

final uploadDownloaderProvider = Provider<UploadDownloader>((ref) {
  final client = ref.watch(authenticatedClientProvider);
  return defaultUploadDownloader(httpClient: client.rawClient);
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final recordingRepo = ref.watch(localRecordingRepositoryProvider);
  final storytellerRepo = ref.watch(localStorytellerRepositoryProvider);
  final connectivity = ref.watch(connectivityServiceProvider);
  final client = ref.watch(authenticatedClientProvider);
  final downloader = ref.watch(uploadDownloaderProvider);
  return SyncEngineImpl(
    recordingRepo: recordingRepo,
    storytellerRepo: storytellerRepo,
    connectivity: connectivity,
    client: client,
    recordingApi: ref.watch(recordingApiRepositoryProvider),
    signedInUserId: () => ref.read(authNotifierProvider).currentUser?.id,
    uploadDownloader: downloader,
  );
});

final backgroundSyncServiceProvider = Provider<BackgroundSyncService>(
  (_) => BackgroundSyncService(),
);

final uploadForegroundServiceProvider = Provider<UploadForegroundService>(
  (_) => UploadForegroundService(),
);
