import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';

const _mb = 1024 * 1024;

void main() {
  Future<int> minutesLeftWith(int freeMb) async {
    final guard = StorageGuard(freeBytes: () async => freeMb * _mb);
    final check = await guard.checkBeforeStart();
    return check.estimatedSeconds ~/ 60;
  }

  test(
    '60 MB free fits about 21 minutes, not the 42 of the raw space',
    () async {
      expect(await minutesLeftWith(60), 21);
    },
  );

  test('30 MB free fits about 5 minutes, where it stops by itself', () async {
    expect(await minutesLeftWith(30), 5);
  });

  test('at or under the force-stop floor nothing fits', () async {
    expect(await minutesLeftWith(20), 0);
    expect(await minutesLeftWith(5), 0);
  });

  group('the recorder saying space runs short', () {
    late ProviderContainer app;

    setUp(() {
      app = ProviderContainer();
      addTearDown(app.dispose);
    });

    RecordingState state() => app.read(recordingSessionNotifierProvider);

    test('puts the minutes that fit on the band', () {
      app
          .read(recordingSessionNotifierProvider.notifier)
          .noteStorageCritical(4 * 60 + 30);

      expect(state().storageBand.severity, StorageBannerSeverity.critical);
      expect(state().storageBand.minutesLeft, 4);
    });
  });
}
