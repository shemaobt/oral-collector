import 'dart:async';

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
import 'package:shared_preferences/shared_preferences.dart';

class _StartSpy extends RecordingSessionNotifier {
  bool Function()? stillWanted;

  @override
  RecordingState build() => const RecordingState();

  @override
  Future<StorageCheck<PreStartSeverity>> checkStorageBeforeStart() async =>
      const StorageCheck(
        severity: PreStartSeverity.ok,
        freeBytes: 1 << 40,
        estimatedSeconds: 1 << 20,
      );

  @override
  Future<bool> startRecording(
    String genreId,
    String subcategoryId, {
    String? projectId,
    String? genreName,
    String? subcategoryName,
    bool Function()? stillWanted,
  }) async {
    this.stillWanted = stillWanted;
    return true;
  }
}

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'a start that settles while the screen is leaving is not wanted',
    (tester) async {
      final spy = _StartSpy();
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recordingSessionNotifierProvider.overrideWith(() => spy),
            inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
          ],
          child: MaterialApp(
            navigatorKey: navigator,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const Scaffold(body: Text('home')),
          ),
        ),
      );
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: RecordingStep(
                genreId: 'g',
                subcategoryId: 's',
                startsAtOnce: true,
                onRecordingComplete: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(spy.stillWanted!(), isTrue);

      navigator.currentState!.pop();
      await tester.pump(const Duration(milliseconds: 50));

      expect(spy.stillWanted!(), isFalse);
      await tester.pumpAndSettle();
    },
  );
}
