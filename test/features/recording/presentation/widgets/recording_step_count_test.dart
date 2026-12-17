import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
import 'package:oral_collector/features/recording/presentation/microphone_blocked_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_step.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/record_button.dart';
import 'package:oral_collector/shared/widgets/recording_countdown.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _asks = 0;
var _starts = 0;
var _microphone = true;
var _startTakes = Duration.zero;
var _initial = const RecordingState();
var _blocked = false;
var _severity = PreStartSeverity.ok;
Completer<void>? _gate;
final _atOnce = ValueNotifier(false);

class _Spy extends RecordingSessionNotifier {
  @override
  RecordingState build() => _initial;

  @override
  Future<StorageCheck<PreStartSeverity>> checkStorageBeforeStart() async =>
      StorageCheck(
        severity: _severity,
        freeBytes: 1 << 40,
        estimatedSeconds: 1 << 20,
      );

  @override
  Future<bool> askBeforeStart() async {
    _asks++;
    await _gate?.future;
    return _microphone;
  }

  @override
  bool isMicrophoneBlocked() => _blocked;

  @override
  Future<bool> startRecording(
    String genreId,
    String subcategoryId, {
    String? projectId,
    String? genreName,
    String? subcategoryName,
    bool Function()? stillWanted,
  }) async {
    _starts++;
    await Future<void>.delayed(_startTakes);
    state = const RecordingState(isRecording: true);
    return true;
  }
}

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

Future<void> _open(WidgetTester tester, {required bool startsAtOnce}) async {
  _atOnce.value = startsAtOnce;
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('start')),
      GoRoute(path: '/home', builder: (_, _) => const Text('home')),
      GoRoute(
        path: '/record',
        builder: (_, _) => Scaffold(
          body: ValueListenableBuilder(
            valueListenable: _atOnce,
            builder: (_, atOnce, _) => RecordingStep(
              genreId: 'g',
              subcategoryId: 's',
              startsAtOnce: atOnce,
              onRecordingComplete: (_) {},
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/microphone-blocked',
        builder: (_, _) => const MicrophoneBlockedScreen(),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        recordingSessionNotifierProvider.overrideWith(_Spy.new),
        inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
        microphoneAllowedProvider.overrideWithValue(() async => _microphone),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
  unawaited(router.push('/record'));
  await tester.pump();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _asks = _starts = 0;
    _microphone = true;
    _startTakes = Duration.zero;
    _initial = const RecordingState();
    _blocked = false;
    _severity = PreStartSeverity.ok;
    _gate = null;
  });

  for (final still in [false, true]) {
    testWidgets('a screen that opens to record shows only the count, starts '
        'at the end of the 1 and keeps the screen until it has started'
        '${still ? ' (less motion)' : ''}', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: still);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      _startTakes = const Duration(milliseconds: 900);
      await _open(tester, startsAtOnce: true);
      expect(find.byType(RecordButton).hitTestable(), findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 2800));
      expect(_starts, 0);
      await tester.pump(const Duration(milliseconds: 100));

      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(RecordButton).hitTestable(), findsNothing);
      }
      await tester.tap(find.byType(RecordingCountdown));
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));

      expect(_asks, 1);
      expect(_starts, 1);
      expect(find.byType(RecordingCountdown), findsNothing);
    });
  }

  final cancels = <(String, Future<void> Function(WidgetTester))>[
    ('a tap on the count', (t) => t.tap(find.byType(RecordingCountdown))),
    ('the phone back', (t) => t.binding.handlePopRoute()),
    (
      'the app going to the background',
      (t) async {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        await t.pump(const Duration(seconds: 5));
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      },
    ),
  ];
  for (final fromDisc in [false, true]) {
    for (final (name, cancel) in cancels) {
      testWidgets('$name cancels a count that came from '
          '${fromDisc ? 'the ready disc' : 'the bar'}: records nothing and '
          'stays where the person was', (tester) async {
        await _open(tester, startsAtOnce: !fromDisc);
        await tester.pump(const Duration(milliseconds: 100));
        if (fromDisc) await tester.tap(find.byType(RecordButton));
        await tester.pump(const Duration(milliseconds: 1500));

        await cancel(tester);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 5));

        expect(_starts, 0);
        expect(find.text('start'), fromDisc ? findsNothing : findsOneWidget);
        expect(
          find.byType(RecordButton).hitTestable(),
          fromDisc ? findsOneWidget : findsNothing,
        );
      });
    }
  }

  testWidgets('a brief inactive state does not cancel the count', (
    tester,
  ) async {
    await _open(tester, startsAtOnce: true);
    await tester.pump(const Duration(milliseconds: 500));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 4));

    expect(_starts, 1);
  });

  testWidgets('leaving the app during the check starts no count', (
    tester,
  ) async {
    _gate = Completer();
    await _open(tester, startsAtOnce: true);
    await tester.pump(const Duration(milliseconds: 100));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    _gate!.complete();
    await tester.pump(const Duration(seconds: 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 5));

    expect(_starts, 0);
    expect(find.text('start'), findsOneWidget);
  });

  testWidgets('a tap just after the 1 does not leave the recording that '
      'is starting', (tester) async {
    await _open(tester, startsAtOnce: true);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byType(RecordingCountdown));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('start'), findsNothing);
    expect(_starts, 1);
  });

  testWidgets('answering the low-space warning after coming back from the '
      'background still counts', (tester) async {
    _severity = PreStartSeverity.warn;
    await _open(tester, startsAtOnce: true);
    await tester.pump(const Duration(milliseconds: 500));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Record'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 4));

    expect(_starts, 1);
  });

  testWidgets('allowing the microphone on the blocked screen starts the '
      'count by itself', (tester) async {
    _microphone = false;
    _blocked = true;
    await _open(tester, startsAtOnce: true);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MicrophoneBlockedScreen), findsOneWidget);

    _microphone = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(RecordingCountdown), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(_starts, 1);
  });

  testWidgets('«Gravar» during the check of a disc tap asks once', (
    tester,
  ) async {
    _gate = Completer();
    await _open(tester, startsAtOnce: false);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(RecordButton).hitTestable());
    await tester.pump();

    _atOnce.value = true;
    await tester.pump(const Duration(milliseconds: 100));

    expect(_asks, 1);
  });

  testWidgets('going on after a pause records at once, with no count', (
    tester,
  ) async {
    _initial = const RecordingState(isRecording: true, isPaused: true);
    await _open(tester, startsAtOnce: true);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(RecordingCountdown), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    expect(_asks, 0);
  });

  testWidgets('a refused question starts no count and the disc shows', (
    tester,
  ) async {
    _microphone = false;
    await _open(tester, startsAtOnce: true);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(RecordingCountdown), findsNothing);
    expect(find.byType(RecordButton).hitTestable(), findsOneWidget);
  });

  testWidgets('two taps on the disc ask once and make one count', (
    tester,
  ) async {
    await _open(tester, startsAtOnce: false);
    await tester.pump(const Duration(milliseconds: 100));

    final disc = find.byType(RecordButton).hitTestable();
    await tester.tap(disc);
    await tester.tap(disc, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));

    expect(_asks, 1);
  });
}
