import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

class UploadingSync extends SyncNotifier {
  @override
  SyncState build() => const SyncState(
    isOnline: true,
    pendingCount: 3,
    pendingUploadCount: 3,
    uploadingId: 'r1',
    autoUploadWifiOnly: false,
  );

  @override
  Future<void> processQueue() async {}

  void advance() => state = state.copyWith(
    syncProgress: 40,
    totalUploadedBytes: 4000,
    uploadSpeedBps: 200,
  );

  void connect(bool online) => state = state.copyWith(isOnline: online);

  void holdForWifi() => state = state.copyWith(autoUploadWifiOnly: true);
}

Future<int> buildsOf<T extends Widget>(
  WidgetTester tester,
  void Function() change,
) async {
  var builds = 0;
  debugOnRebuildDirtyWidget = (element, _) {
    if (element.widget is T) builds++;
  };
  try {
    change();
    await tester.pump();
  } finally {
    debugOnRebuildDirtyWidget = null;
  }
  return builds;
}
