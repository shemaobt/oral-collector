import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/sync/data/services/background_sync_service.dart';

void main() {
  late BackgroundSyncService service;
  late int asks;

  setUp(() {
    service = BackgroundSyncService();
    asks = 0;
  });
  tearDown(() => service.dispose());

  void drive(WidgetTester tester, List<AppLifecycleState> states) {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  const leave = [
    AppLifecycleState.resumed,
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const comeBack = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  group('while the app is shown', () {
    testWidgets('asks when it starts and then once a minute', (tester) async {
      service.askNowAndEveryMinuteWhileShown(() => asks++);
      expect(asks, 1);

      await tester.pump(const Duration(seconds: 59));
      expect(asks, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(asks, 2);
      await tester.pump(const Duration(minutes: 3));
      expect(asks, 5);
      service.dispose();
    });

    testWidgets('asks nothing in the background, and at once on coming back, '
        'with one minute timer', (tester) async {
      service.askNowAndEveryMinuteWhileShown(() => asks++);
      drive(tester, leave);
      await tester.pump(const Duration(minutes: 10));
      expect(asks, 1);

      drive(tester, comeBack);
      expect(asks, 2);
      await tester.pump(const Duration(minutes: 1));
      expect(asks, 3);
      service.dispose();
    });

    testWidgets(
      'a dialog or the notification shade over it asks nothing more',
      (tester) async {
        service.askNowAndEveryMinuteWhileShown(() => asks++);
        drive(tester, const [
          AppLifecycleState.resumed,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]);
        expect(asks, 1);
        service.dispose();
      },
    );

    testWidgets('left before the checks at launch ended, waits to be shown', (
      tester,
    ) async {
      drive(tester, leave);
      service.askNowAndEveryMinuteWhileShown(() => asks++);
      await tester.pump(const Duration(minutes: 2));
      expect(asks, 0);

      drive(tester, comeBack);
      expect(asks, 1);
      service.dispose();
    });
  });

  testWidgets('every minute asks only after the first minute, shown or not', (
    tester,
  ) async {
    service.askEveryMinute(() => asks++);
    expect(asks, 0);
    await tester.pump(const Duration(minutes: 1));
    expect(asks, 1);

    drive(tester, leave);
    await tester.pump(const Duration(minutes: 1));
    expect(asks, 2);
    drive(tester, comeBack);
    expect(asks, 2);
    service.dispose();
  });
}
