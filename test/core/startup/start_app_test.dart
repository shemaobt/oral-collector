import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/startup/app_startup.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'the first screen shows while the notifications are still starting',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notificationsReady = Completer<void>();
      var notificationsStarted = false;

      unawaited(
        startApp(
          container,
          const StartupSplash(),
          afterFirstFrame: () {
            notificationsStarted = true;
            return notificationsReady.future;
          },
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Oral Collector'), findsOneWidget);
      expect(notificationsStarted, isTrue);
      notificationsReady.complete();
    },
  );
}
