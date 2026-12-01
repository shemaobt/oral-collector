import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_finalization_service.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';

import '../../../../support/signed_in.dart';

class _MockSessionRepo extends Mock implements RecordingSessionRepository {}

class _MockFinalizationService extends Mock
    implements RecordingFinalizationService {}

class _MockRecoveryCoordinator extends Mock implements RecoveryCoordinator {}

class _MockSession extends Mock implements RecordingSession {}

void main() {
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
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  ProviderContainer makeContainer({String signedIn = 'user-a'}) =>
      ProviderContainer(
        overrides: [
          signedInAs(signedIn),
          recordingSessionRepositoryProvider.overrideWithValue(repo),
          recordingFinalizationServiceProvider.overrideWithValue(service),
          recoveryCoordinatorProvider.overrideWithValue(coordinator),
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

  test('finalize throws: save does not rethrow, returns null, and keeps the '
      'session recoverable', () async {
    stubFinalizeThrows(Exception('ffmpeg failed'));

    final container = makeContainer();
    addTearDown(container.dispose);
    final notifier = container.read(
      interruptedSessionsNotifierProvider.notifier,
    );

    await expectLater(notifier.save('s1'), completion(isNull));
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

  test('finalize returns null without throwing: keeps the session recoverable '
      'instead of marking it recovered', () async {
    stubFinalizeReturns(null);

    final container = makeContainer();
    addTearDown(container.dispose);
    final notifier = container.read(
      interruptedSessionsNotifierProvider.notifier,
    );

    expect(await notifier.save('s1'), isNull);
    verifyNever(() => repo.markRecovered(any()));
    verifyNever(
      () => repo.recoverWithFinalizedAudio(
        any(),
        filePath: any(named: 'filePath'),
        durationSeconds: any(named: 'durationSeconds'),
      ),
    );
  });
}
