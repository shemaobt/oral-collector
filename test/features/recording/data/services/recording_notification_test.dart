import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/data/services/recording_notification.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');

  late Completer<void> pluginReady;
  late Map<Object?, Object?> onScreen;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    IOSFlutterLocalNotificationsPlugin.registerWith();
    pluginReady = Completer<void>();
    onScreen = {};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'initialize':
              await pluginReady.future;
              return true;
            case 'show':
              final shown = call.arguments as Map;
              onScreen[shown['id']] = shown['title'];
            case 'cancel':
              onScreen.remove(call.arguments);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'a recording started before the plugin is ready shows its notification once it is',
    () async {
      final notification = RecordingNotification.instance;
      unawaited(notification.init());
      final showing = notification.showActive(title: 'Recording', body: '');
      await pumpEventQueue();
      expect(onScreen, isEmpty);

      pluginReady.complete();
      await showing;

      expect(onScreen.values, ['Recording']);

      await notification.clear();
      expect(onScreen, isEmpty);
    },
  );
}
