import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/providers/active_project_provider.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_finalization_service.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/data/services/recovery_disk.dart';
import 'package:oral_collector/features/recording/data/services/segment_paths.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/refused_microphone.dart';
import '../../../../support/signed_in.dart';

class _MockSessionRepo extends Mock implements RecordingSessionRepository {}

class _MockFinalizationService extends Mock
    implements RecordingFinalizationService {}

class _MockRecoveryCoordinator extends Mock implements RecoveryCoordinator {}

class _MockSession extends Mock implements RecordingSession {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(Duration.zero);
  });

  late _MockSessionRepo repo;
  late _MockFinalizationService service;
  late _MockRecoveryCoordinator coordinator;
  late _MockSession session;
  late Directory tmp;
  late String segPath;

  setUp(() {
    repo = _MockSessionRepo();
    service = _MockFinalizationService();
    coordinator = _MockRecoveryCoordinator();
    session = _MockSession();

    tmp = Directory.systemTemp.createTempSync('interrupted_save_test_');
    segPath = '${tmp.path}/seg_0.m4a';
    File(segPath).writeAsBytesSync(const [0, 1, 2, 3]);

    when(() => session.id).thenReturn('s1');
    when(() => session.userId).thenReturn('user-a');
    when(() => session.totalDurationSeconds).thenReturn(10.0);
    when(() => repo.getById('s1')).thenAnswer((_) async => session);
    when(() => repo.decodeSegmentPaths(session)).thenReturn([segPath]);
    when(() => repo.markRecovered(any())).thenAnswer((_) async {});
    when(
      () => repo.recoverWithFinalizedAudio(
        any(),
        filePath: any(named: 'filePath'),
        durationSeconds: any(named: 'durationSeconds'),
      ),
    ).thenAnswer((_) async {});
    when(() => repo.markDiscarded(any())).thenAnswer((_) async {});
    when(() => coordinator.refresh()).thenAnswer((_) async {});
    when(
      () => coordinator.attachUnlistedSegments(session),
    ).thenAnswer((_) async => session);
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  ProviderContainer makeContainer({String signedIn = 'user-a'}) =>
      ProviderContainer(
        overrides: [
          signedInAs(signedIn),
          activeProjectProvider.overrideWithValue(null),
          recordingSessionRepositoryProvider.overrideWithValue(repo),
          recordingFinalizationServiceProvider.overrideWithValue(service),
          recoveryCoordinatorProvider.overrideWithValue(coordinator),
          storageGuardProvider.overrideWithValue(
            StorageGuard(
              freeBytes: () async =>
                  throw PlatformException(code: 'no free space reading'),
            ),
          ),
        ],
      );

  void stubFinalizeThrows(Object error) {
    when(
      () => service.finalize(
        sessionId: any(named: 'sessionId'),
        segmentPaths: any(named: 'segmentPaths'),
        totalDuration: any(named: 'totalDuration'),
        deleteSources: any(named: 'deleteSources'),
      ),
    ).thenThrow(error);
  }

  void stubFinalizeReturns(FinalizationOutcome? outcome) {
    when(
      () => service.finalize(
        sessionId: any(named: 'sessionId'),
        segmentPaths: any(named: 'segmentPaths'),
        totalDuration: any(named: 'totalDuration'),
        deleteSources: any(named: 'deleteSources'),
      ),
    ).thenAnswer((_) async => outcome);
  }

  test('a second «Salvar» while the first one joins does not join again, '
      'and one after it does', () async {
    final joining = Completer<FinalizationOutcome?>();
    when(
      () => service.finalize(
        sessionId: any(named: 'sessionId'),
        segmentPaths: any(named: 'segmentPaths'),
        totalDuration: any(named: 'totalDuration'),
        deleteSources: any(named: 'deleteSources'),
      ),
    ).thenAnswer((_) => joining.future);
    final container = makeContainer();
    addTearDown(container.dispose);
    final notifier = container.read(
      interruptedSessionsNotifierProvider.notifier,
    );

    final first = notifier.save('s1');
    final second = notifier.save('s1');
    joining.complete(
      FinalizationOutcome(
        result: RecordingResult(
          filePath: '${tmp.path}/out.m4a',
          durationSeconds: 10,
        ),
      ),
    );
    await first;
    expect(await second, isNull);
    await notifier.save('s1');

    verify(
      () => service.finalize(
        sessionId: 's1',
        segmentPaths: any(named: 'segmentPaths'),
        totalDuration: any(named: 'totalDuration'),
        deleteSources: any(named: 'deleteSources'),
      ),
    ).called(2);
  });

  test('finalize throws where free space cannot be measured: save fails '
      'without blaming space, and keeps the session recoverable', () async {
    stubFinalizeThrows(Exception('ffmpeg failed'));

    final container = makeContainer();
    addTearDown(container.dispose);
    final notifier = container.read(
      interruptedSessionsNotifierProvider.notifier,
    );

    await expectLater(
      notifier.save('s1'),
      throwsA(isA<SaveFailed>().having((f) => f.noSpace, 'noSpace', isFalse)),
    );
    verifyNever(() => repo.markRecovered(any()));
    verifyNever(
      () => repo.recoverWithFinalizedAudio(
        any(),
        filePath: any(named: 'filePath'),
        durationSeconds: any(named: 'durationSeconds'),
      ),
    );
    verifyNever(() => repo.markDiscarded(any()));
    verify(() => coordinator.refresh()).called(1);
  });

  test(
    'save: finalizes WITHOUT deleting sources, returns the result, and defers '
    'markRecovered (the session stays recoverable until confirmRecovery)',
    () async {
      final result = RecordingResult(
        filePath: '${tmp.path}/out.m4a',
        durationSeconds: 10,
      );
      stubFinalizeReturns(FinalizationOutcome(result: result));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier = container.read(
        interruptedSessionsNotifierProvider.notifier,
      );

      final returned = await notifier.save('s1');

      expect(returned?.filePath, '${tmp.path}/out.m4a');
      verify(
        () => service.finalize(
          sessionId: 's1',
          segmentPaths: any(named: 'segmentPaths'),
          totalDuration: any(named: 'totalDuration'),
          deleteSources: false,
        ),
      ).called(1);
      verifyNever(() => repo.markRecovered(any()));
      verifyNever(
        () => repo.recoverWithFinalizedAudio(
          any(),
          filePath: any(named: 'filePath'),
          durationSeconds: any(named: 'durationSeconds'),
        ),
      );
    },
  );

  test('only who recorded a session can recover it to save', () async {
    final result = RecordingResult(
      filePath: '${tmp.path}/out.m4a',
      durationSeconds: 10,
    );
    stubFinalizeReturns(FinalizationOutcome(result: result));

    final asB = makeContainer(signedIn: 'user-b');
    addTearDown(asB.dispose);
    expect(
      await asB.read(interruptedSessionsNotifierProvider.notifier).save('s1'),
      isNull,
    );
    expect(File(segPath).existsSync(), isTrue);

    final asA = makeContainer();
    addTearDown(asA.dispose);
    final saved = await asA
        .read(interruptedSessionsNotifierProvider.notifier)
        .save('s1');
    expect(saved?.filePath, '${tmp.path}/out.m4a');
  });

  test('confirmRecovery: marks the session recovered and deletes the session '
      'segments except the kept (finalized) file', () async {
    final keep = '${tmp.path}/out.m4a';
    File(keep).writeAsBytesSync(const [9, 9, 9]);

    final container = makeContainer();
    addTearDown(container.dispose);
    final notifier = container.read(
      interruptedSessionsNotifierProvider.notifier,
    );

    await notifier.confirmRecovery(
      's1',
      keepPath: keep,
      durationSeconds: 1080.0,
    );

    // The kept file IS the finalized recording, so confirming a recovery
    // anchors the row to it rather than only flipping the status (ENG-420).
    verify(
      () => repo.recoverWithFinalizedAudio(
        's1',
        filePath: keep,
        durationSeconds: 1080.0,
      ),
    ).called(1);
    verify(() => coordinator.refresh()).called(1);
    expect(File(segPath).existsSync(), isFalse);
    expect(File(keep).existsSync(), isTrue);
  });

  test('finalize returns null without throwing: save fails and keeps the '
      'session recoverable instead of marking it recovered', () async {
    stubFinalizeReturns(null);

    final container = makeContainer();
    addTearDown(container.dispose);
    final notifier = container.read(
      interruptedSessionsNotifierProvider.notifier,
    );

    await expectLater(notifier.save('s1'), throwsA(isA<SaveFailed>()));
    verifyNever(() => repo.markRecovered(any()));
    verifyNever(
      () => repo.recoverWithFinalizedAudio(
        any(),
        filePath: any(named: 'filePath'),
        durationSeconds: any(named: 'durationSeconds'),
      ),
    );
  });

  group('two kept recordings, 3:12 today and 0:45 yesterday', () {
    late Directory docs;
    late AppDatabase db;
    late ProviderContainer app;
    final audio = <String, List<int>>{};

    Future<void> keep(String id, double seconds, DateTime startedAt) async {
      final path = SegmentPaths.forSegment(docs.path, id, 0);
      File(path).writeAsBytesSync(audio[id] = [id.length, ...utf8.encode(id)]);
      await RecordingSessionRepository(db).insertSession(
        RecordingSessionsCompanion.insert(
          id: id,
          projectId: 'proj-1',
          genreId: 'genre-1',
          userId: const Value('user-a'),
          startedAt: startedAt,
          status: const Value('crashed'),
          totalDurationSeconds: Value(seconds),
          segmentPathsJson: Value(jsonEncode([path])),
        ),
      );
    }

    List<int>? audioOf(String id) {
      final file = File(SegmentPaths.forSegment(docs.path, id, 0));
      return file.existsSync() ? file.readAsBytesSync() : null;
    }

    List<File> trash() {
      final dir = Directory('${docs.path}/.trash');
      return dir.existsSync() ? dir.listSync().whereType<File>().toList() : [];
    }

    List<String> listed() => [
      for (final s in app.read(interruptedSessionsProvider)) s.sessionId,
    ];

    InterruptedSessionsNotifier sheet() =>
        app.read(interruptedSessionsNotifierProvider.notifier);

    ProviderContainer open([List<Override> more = const []]) =>
        ProviderContainer(
          overrides: [
            signedInAs('user-a'),
            activeProjectProvider.overrideWithValue(null),
            appDatabaseProvider.overrideWithValue(db),
            recoveryCoordinatorProvider.overrideWith(
              (ref) => RecoveryCoordinator(
                ref,
                disk: RecoveryDisk(documentsPath: () async => docs.path),
              ),
            ),
            ...more,
          ],
        );

    setUp(() async {
      docs = Directory.systemTemp.createTempSync('para_salvar_');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      db = AppDatabase.forTesting(NativeDatabase.memory());
      app = open();
      final now = DateTime.now();
      await keep('today', 192, now);
      await keep('yesterday', 45, now.subtract(const Duration(days: 1)));
      await app.read(recoveryCoordinatorProvider).refresh();
    });

    tearDown(() async {
      app.dispose();
      await db.close();
      if (docs.existsSync()) docs.deleteSync(recursive: true);
    });

    test('«Descartar» on the 0:45 takes it from the list into the trash and '
        'leaves the 3:12 untouched', () async {
      await sheet().putInTrash('yesterday');

      expect(listed(), ['today']);
      expect(audioOf('yesterday'), isNull);
      expect(
        trash().where(
          (f) => listEquals(f.readAsBytesSync(), audio['yesterday']),
        ),
        hasLength(1),
      );
      expect(audioOf('today'), audio['today']);
    });

    test('on the web «Descartar» confirmed deletes the finished audio from '
        'the browser and the recording leaves', () async {
      final browser = {'audio/web.webm'};
      app.dispose();
      app = open([
        isWebPlatformProvider.overrideWithValue(true),
        deleteFileProvider.overrideWithValue(
          (key) async => browser.remove(key),
        ),
      ]);
      await RecordingSessionRepository(db).insertSession(
        RecordingSessionsCompanion.insert(
          id: 'web',
          projectId: 'proj-1',
          genreId: 'genre-1',
          userId: const Value('user-a'),
          startedAt: DateTime.now(),
          status: const Value('crashed'),
          finalizedAudioPath: const Value('audio/web.webm'),
        ),
      );

      await sheet().discard('web');

      expect(browser, isEmpty);
      expect(
        (await RecordingSessionRepository(db).getById('web'))?.status,
        'discarded',
      );
    });

    test(
      'a recording kept with only its finished audio, as «Depois» and the '
      'web keep it, lists that audio\'s length and nothing to resume',
      () async {
        final finished = File('${docs.path}/finished.m4a')
          ..writeAsBytesSync([1, 2]);
        await RecordingSessionRepository(db).insertSession(
          RecordingSessionsCompanion.insert(
            id: 'finished',
            projectId: 'proj-1',
            genreId: 'genre-1',
            userId: const Value('user-a'),
            startedAt: DateTime.now(),
            status: const Value('crashed'),
            finalizedAudioPath: Value(finished.path),
            finalizedDurationSeconds: const Value(2),
          ),
        );

        await app.read(recoveryCoordinatorProvider).refresh();

        final kept = {
          for (final s in app.read(interruptedSessionsProvider)) s.sessionId: s,
        };
        expect(kept['finished']!.totalDuration, const Duration(seconds: 2));
        expect(kept['finished']!.finished, isTrue);
        expect(kept['today']!.finished, isFalse);
      },
    );

    test('«Desfazer» puts the 0:45 back in the list with its audio', () async {
      await sheet().putInTrash('yesterday');

      expect(await sheet().giveBack('yesterday'), isTrue);

      expect(listed(), unorderedEquals(['today', 'yesterday']));
      expect(audioOf('yesterday'), audio['yesterday']);
    });

    test('«Desfazer» after two «Descartar» puts both back with their '
        'audio', () async {
      await sheet().putInTrash('yesterday');
      await sheet().putInTrash('today');

      expect(await sheet().giveBack('yesterday'), isTrue);
      expect(await sheet().giveBack('today'), isTrue);

      expect(listed(), unorderedEquals(['today', 'yesterday']));
      expect(audioOf('yesterday'), audio['yesterday']);
      expect(audioOf('today'), audio['today']);
    });

    test('«Descartar todas» deletes both recordings and empties the '
        'list', () async {
      await sheet().discardAll(listed());

      expect(listed(), isEmpty);
      expect(audioOf('today'), isNull);
      expect(audioOf('yesterday'), isNull);
      expect(trash(), isEmpty);
    });
    test('«Continuar gravando» with the microphone blocked says so and leaves '
        'the 3:12 in the list with all its audio', () async {
      SharedPreferences.setMockInitialValues({});
      refuseMicrophone(addTearDown);
      final recording = app.read(recordingSessionNotifierProvider.notifier);
      await recording.loadInterruptedSession('today');

      await recording.resumeRecording();

      expect(recording.isMicrophoneBlocked(), isTrue);
      final state = app.read(recordingSessionNotifierProvider);
      expect(state.isInProgress, isFalse);
      expect(state.sessionId, isNull);
      expect(listed(), containsAll(['today', 'yesterday']));
      expect(audioOf('today'), audio['today']);
      expect(
        (await RecordingSessionRepository(db).getById('today'))?.status,
        'crashed',
      );
    });

    test('«Continuar gravando» on the 3:12 waits paused at 3:12 on that '
        'session, its audio kept', () async {
      final recording = app.read(recordingSessionNotifierProvider.notifier);

      expect(await recording.loadInterruptedSession('today'), isTrue);

      final state = app.read(recordingSessionNotifierProvider);
      expect(state.isPaused, isTrue);
      expect(state.elapsed, const Duration(minutes: 3, seconds: 12));
      expect(state.sessionId, 'today');
      expect(audioOf('today'), audio['today']);
    });

    test(
      'the disc plays the finished audio when the session has one',
      () async {
        final finished = '${docs.path}/finished_today.m4a';
        File(finished).writeAsBytesSync(const [7, 7, 7]);
        final repo = RecordingSessionRepository(db);
        await repo.completeWithFinalizedAudio(
          'today',
          filePath: finished,
          durationSeconds: 192,
        );
        await repo.markCrashed('today');

        expect(await sheet().audioOf('today'), [finished]);
      },
    );

    test('an interrupted session plays its segments in order', () async {
      final segments = [
        for (var i = 0; i < 3; i++)
          SegmentPaths.forSegment(docs.path, 'cut', i),
      ];
      for (final path in segments) {
        File(path).writeAsBytesSync(const [1]);
      }
      await RecordingSessionRepository(db).insertSession(
        RecordingSessionsCompanion.insert(
          id: 'cut',
          projectId: 'proj-1',
          genreId: 'genre-1',
          userId: const Value('user-a'),
          startedAt: DateTime.now(),
          status: const Value('crashed'),
          segmentPathsJson: Value(jsonEncode(segments)),
        ),
      );

      expect(await sheet().audioOf('cut'), segments);
    });
  });
}
