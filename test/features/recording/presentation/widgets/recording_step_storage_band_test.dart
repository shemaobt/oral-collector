import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_step.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Session extends RecordingSessionNotifier {
  _Session(this._initial);
  final RecordingState _initial;

  @override
  RecordingState build() => _initial;
}

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

Future<void> _pump(WidgetTester tester, RecordingState state) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1200, 3600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        recordingSessionNotifierProvider.overrideWith(() => _Session(state)),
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
            genreId: 'g1',
            subcategoryId: 's1',
            onRecordingComplete: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('while recording on little space the band says the minutes '
      'that fit, not the minutes recorded', (tester) async {
    await _pump(
      tester,
      const RecordingState(
        isRecording: true,
        storageBand: StorageBand(StorageBannerSeverity.critical, 4),
        lastCheckpointAt: Duration(minutes: 9),
      ),
    );

    expect(find.textContaining('Low space.'), findsOneWidget);
    expect(find.textContaining('About 4 minutes fit.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the last minute reads «less than 1 minute»', (tester) async {
    await _pump(
      tester,
      const RecordingState(
        isRecording: true,
        storageBand: StorageBand(StorageBannerSeverity.critical),
      ),
    );

    expect(find.textContaining('Less than 1 minute fits.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
