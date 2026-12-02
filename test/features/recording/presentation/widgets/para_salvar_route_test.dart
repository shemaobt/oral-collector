import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/microphone_blocked_screen.dart';
import 'package:oral_collector/features/recording/presentation/recording_flow_screen.dart';

import '../../../../support/router_app.dart';

class _Player extends Mock implements AudioPlayer {}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

class _Kept extends InterruptedSessionsNotifier {
  @override
  Future<List<String>> audioOf(String sessionId) async => const [];

  @override
  Future<RecordingResult?> save(String sessionId) async => RecordingResult(
    filePath: '$sessionId.m4a',
    durationSeconds: 45,
    sessionId: sessionId,
  );
}

class _Recorder extends RecordingSessionNotifier {
  @override
  RecordingState build() => const RecordingState();

  @override
  Future<bool> loadInterruptedSession(String sessionId) async {
    state = RecordingState(
      isRecording: true,
      isPaused: true,
      elapsed: const Duration(minutes: 3, seconds: 12),
      sessionId: sessionId,
      isPendingResume: true,
      wasResumedSession: true,
    );
    return true;
  }
}

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

class _RefusedOnResume extends _Recorder {
  @override
  Future<void> resumeRecording() async {}

  @override
  bool isMicrophoneBlocked() => true;
}

Future<ProviderContainer> _home(
  WidgetTester tester, {
  RecordingSessionNotifier Function() recorder = _Recorder.new,
}) {
  final player = _Player();
  when(() => player.playerStateStream).thenAnswer((_) => const Stream.empty());
  when(() => player.setAudioSource(any())).thenAnswer((_) async => null);
  when(player.dispose).thenAnswer((_) async {});
  return pumpApp(
    tester,
    at: '/home',
    overrides: [
      homeNotifierProvider.overrideWith(_QuietHome.new),
      latestRecordingsProvider.overrideWith((ref) => const AsyncData([])),
      audioPlayerFactoryProvider.overrideWithValue(() => player),
      interruptedSessionsNotifierProvider.overrideWith(_Kept.new),
      recordingSessionNotifierProvider.overrideWith(recorder),
      inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
      interruptedSessionsProvider.overrideWith(
        (_) => [
          InterruptedSession(
            sessionId: 'today',
            genreId: 'g1',
            subcategoryId: null,
            totalDuration: const Duration(minutes: 3, seconds: 12),
            startedAt: DateTime.now(),
            segmentCount: 1,
          ),
        ],
      ),
    ],
  );
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.text('to save'));
  await settle(tester);
}

void main() {
  setUpAll(() => registerFallbackValue(AudioSource.uri(Uri())));

  testWidgets('Home › Salvar › «Continuar gravando» opens the recording '
      'screen paused at 3:12 on that session', (tester) async {
    final app = await _home(tester);
    await _openSheet(tester);

    await tester.tap(find.text('Continue recording'));
    await settle(tester);

    expect(find.byType(RecordingFlowScreen), findsOneWidget);
    final state = app.read(recordingSessionNotifierProvider);
    expect(state.sessionId, 'today');
    expect(state.isPaused, isTrue);
    expect(
      app
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .last
          .matchedLocation,
      '/record-flow',
    );
  });

  testWidgets(
    '«Continuar gravando» then «Continue» with the microphone blocked '
    'opens the blocked screen',
    (tester) async {
      await _home(tester, recorder: _RefusedOnResume.new);
      await _openSheet(tester);
      await tester.tap(find.text('Continue recording'));
      await settle(tester);

      await tester.tap(find.text('Continue'));
      await settle(tester);

      expect(find.byType(MicrophoneBlockedScreen), findsOneWidget);
    },
  );

  testWidgets('Home › Salvar › «Salvar» opens the form with that '
      'recording', (tester) async {
    final app = await _home(tester);
    await _openSheet(tester);

    await tester.tap(find.text('Save').last);
    await settle(tester);

    expect(app.read(pendingRecoveryProvider)?.sessionId, 'today');
    expect(
      app
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .last
          .matchedLocation,
      '/recovery-confirm',
    );
  });
}
