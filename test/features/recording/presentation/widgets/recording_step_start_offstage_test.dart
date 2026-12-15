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

bool Function()? _stillWanted;

class _StartSpy extends RecordingSessionNotifier {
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
  Future<bool> askBeforeStart() async => true;

  @override
  Future<bool> startRecording(
    String genreId,
    String subcategoryId, {
    String? projectId,
    String? genreName,
    String? subcategoryName,
    bool Function()? stillWanted,
  }) async {
    _stillWanted = stillWanted;
    return true;
  }
}

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

Future<GlobalKey<NavigatorState>> _pushRecordingScreen(
  WidgetTester tester,
) async {
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        recordingSessionNotifierProvider.overrideWith(_StartSpy.new),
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
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
  return navigator;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'a start that settles while the screen is leaving is not wanted',
    (tester) async {
      final navigator = await _pushRecordingScreen(tester);
      expect(_stillWanted!(), isTrue);

      navigator.currentState!.pop();
      await tester.pump(const Duration(milliseconds: 50));

      expect(_stillWanted!(), isFalse);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a start that settles under a dialog is still wanted', (
    tester,
  ) async {
    final navigator = await _pushRecordingScreen(tester);

    unawaited(
      showDialog<void>(
        context: navigator.currentContext!,
        builder: (_) => const AlertDialog(title: Text('leave?')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('leave?'), findsOneWidget);
    expect(_stillWanted!(), isTrue);
  });
}
