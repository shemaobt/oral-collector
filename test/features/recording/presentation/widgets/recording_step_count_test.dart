import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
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

class _Spy extends RecordingSessionNotifier {
  @override
  RecordingState build() => _initial;

  @override
  Future<StorageCheck<PreStartSeverity>> checkStorageBeforeStart() async =>
      const StorageCheck(
        severity: PreStartSeverity.ok,
        freeBytes: 1 << 40,
        estimatedSeconds: 1 << 20,
      );

  @override
  Future<bool> askBeforeStart() async {
    _asks++;
    return _microphone;
  }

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

Future<void> _open(WidgetTester tester, {required bool startsAtOnce}) =>
    tester.pumpWidget(
      ProviderScope(
        overrides: [
          recordingSessionNotifierProvider.overrideWith(_Spy.new),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: RecordingStep(
              genreId: 'g',
              subcategoryId: 's',
              startsAtOnce: startsAtOnce,
              onRecordingComplete: (_) {},
            ),
          ),
        ),
      ),
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _asks = _starts = 0;
    _microphone = true;
    _startTakes = Duration.zero;
    _initial = const RecordingState();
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
