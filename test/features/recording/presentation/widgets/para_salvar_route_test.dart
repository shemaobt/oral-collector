import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/providers/active_project_provider.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/microphone_blocked_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/recording_flow_screen.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';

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

const _tupi = Project(id: 'p2', name: 'Tupi', languageId: 'l1');

class _TwoProjects extends FakeProjectNotifier {
  @override
  ProjectState build() =>
      const ProjectState(projects: [project, _tupi], activeProject: project);

  @override
  Future<void> setActiveProject(Project next) async =>
      state = state.copyWith(activeProject: next);
}

class _FailingSwitch extends _TwoProjects {
  @override
  Future<void> setActiveProject(Project next) async => throw Exception('prefs');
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

class _LiveRecorder extends _Recorder {
  @override
  RecordingState build() => const RecordingState(isRecording: true);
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
  String madeIn = '',
  ProjectNotifier Function() projects = _TwoProjects.new,
  List<Override> also = const [],
}) {
  final player = _Player();
  when(() => player.playerStateStream).thenAnswer((_) => const Stream.empty());
  when(() => player.setAudioSource(any())).thenAnswer((_) async => null);
  when(player.dispose).thenAnswer((_) async {});
  when(player.pause).thenAnswer((_) async {});
  return pumpApp(
    tester,
    at: '/home',
    overrides: [
      homeNotifierProvider.overrideWith(_QuietHome.new),
      projectNotifierProvider.overrideWith(projects),
      ...also,
      latestRecordingsProvider.overrideWith((ref) => const AsyncData([])),
      audioPlayerFactoryProvider.overrideWithValue(() => player),
      interruptedSessionsNotifierProvider.overrideWith(_Kept.new),
      recordingSessionNotifierProvider.overrideWith(recorder),
      inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
      interruptedSessionsProvider.overrideWith(
        (_) => [
          InterruptedSession(
            sessionId: 'today',
            projectId: madeIn,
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
      '/record',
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

  for (final (name, made, lands) in [
    ('another project', 'p2', 'p2'),
    ('no project', '', 'p1'),
    ('a project the person no longer has', 'gone', 'p1'),
    ('the active project', 'p1', 'p1'),
  ]) {
    testWidgets('«Salvar» on a take made in $name lands in $lands', (
      tester,
    ) async {
      final app = await _home(tester, madeIn: made);
      await _openSheet(tester);

      await tester.tap(find.text('Save').last);
      await settle(tester);

      expect(app.read(activeProjectProvider)?.id, lands);
      expect(app.read(pendingRecoveryProvider)?.sessionId, 'today');
    });
  }

  testWidgets('«Descartar» on a take made in another project keeps the '
      'active one', (tester) async {
    final app = await _home(tester, madeIn: 'p2');
    await _openSheet(tester);

    await tester.tap(find.text('Discard').last);
    await settle(tester);

    expect(app.read(activeProjectProvider)?.id, 'p1');
  });

  testWidgets('«Salvar» on a take of another project while a recording is '
      'live keeps the active project and the sheet', (tester) async {
    final app = await _home(tester, madeIn: 'p2', recorder: _LiveRecorder.new);
    await _openSheet(tester);

    await tester.tap(find.text('Save').last);
    await settle(tester);

    expect(app.read(activeProjectProvider)?.id, 'p1');
    expect(app.read(pendingRecoveryProvider), isNull);
    expect(find.text('Discard'), findsWidgets);
  });

  testWidgets('«Salvar» when the switch fails keeps the active project and '
      'does not open the form', (tester) async {
    final app = await _home(tester, madeIn: 'p2', projects: _FailingSwitch.new);
    await _openSheet(tester);

    await tester.tap(find.text('Save').last);
    await settle(tester);

    expect(app.read(activeProjectProvider)?.id, 'p1');
    expect(app.read(pendingRecoveryProvider), isNull);
  });

  testWidgets('«Salvar» on a take of another project opens the form already '
      'in that project, with its storytellers', (tester) async {
    final read = <String?>[];
    Storyteller told(String project, String name) => Storyteller(
      id: 's-$project',
      projectId: project,
      name: name,
      sex: StorytellerSex.unknown,
      externalAcceptanceConfirmed: false,
      createdAt: DateTime(2026),
    );
    await _home(
      tester,
      madeIn: 'p2',
      also: [
        recentStorytellersProvider.overrideWith((ref) async {
          final id = ref.watch(
            projectNotifierProvider.select((s) => s.activeProject?.id),
          );
          read.add(id);
          return [told('p1', 'Bia'), told('p2', 'Ana')];
        }),
      ],
    );
    await _openSheet(tester);

    await tester.tap(find.text('Save').last);
    await settle(tester);

    expect(read, isNotEmpty);
    expect(read, everyElement('p2'));
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Bia'), findsNothing);
  });
}
