import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/recording/presentation/microphone_blocked_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';

import '../../../support/refused_microphone.dart';
import '../../../support/router_app.dart';

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

void main() {
  late RefusedMicrophone microphone;

  Future<void> comeBack(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
  }

  Future<ProviderContainer> openBlocked(WidgetTester tester) async {
    microphone = refuseMicrophone(addTearDown);
    final app = await pumpApp(
      tester,
      at: '/home',
      overrides: [
        homeNotifierProvider.overrideWith(_QuietHome.new),
        latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
      ],
    );
    unawaited(app.read(routerProvider).push<void>('/microphone-blocked'));
    await settle(tester);
    return app;
  }

  testWidgets('back from Settings with the microphone allowed, the screen '
      'closes by itself and records nothing, asking no permission', (
    tester,
  ) async {
    final app = await openBlocked(tester);
    microphone.granted = true;

    await comeBack(tester);

    expect(find.byType(MicrophoneBlockedScreen), findsNothing);
    expect(app.read(recordingSessionNotifierProvider).sessionId, isNull);
    expect(microphone.asked, [false]);
  });

  testWidgets('back from Settings with the microphone still refused, the '
      'screen stays', (tester) async {
    await openBlocked(tester);

    await comeBack(tester);

    expect(find.byType(MicrophoneBlockedScreen), findsOneWidget);
  });

  testWidgets('with another screen over it, coming back checks nothing', (
    tester,
  ) async {
    await openBlocked(tester);
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(MicrophoneBlockedScreen)),
        builder: (_) => const SizedBox(),
      ),
    );
    await settle(tester);
    microphone.granted = true;

    await comeBack(tester);

    expect(microphone.asked, isEmpty);
    expect(
      find.byType(MicrophoneBlockedScreen, skipOffstage: false),
      findsOneWidget,
    );
  });
}
