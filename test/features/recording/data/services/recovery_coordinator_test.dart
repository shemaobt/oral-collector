import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/config/recording_config.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/platform/recording_active_flag.dart';
import 'package:oral_collector/core/providers/active_project_provider.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/data/services/recovery_disk.dart';
import 'package:oral_collector/features/recording/data/services/segment_paths.dart';
import 'package:oral_collector/features/recording/data/services/wav_header_repair.dart';
import 'package:oral_collector/features/sync/data/services/unowned_pending_claim.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/signed_in.dart';

Project _project(String id) => Project(id: id, name: 'P', languageId: 'pt');

final _activeProject = StateProvider<Project?>((_) => _project('proj-1'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late RecordingSessionRepository repo;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RecordingSessionRepository(db);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        signedInAs('user-a'),
        activeProjectProvider.overrideWith((ref) => ref.watch(_activeProject)),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> seedSession({
    required String id,
    required String status,
    required DateTime startedAt,
    List<String> segmentPaths = const [],
    double totalDurationSeconds = 0.0,
    int lastSegmentIndex = -1,
    String? userId = 'user-a',
  }) async {
    await repo.insertSession(
      RecordingSessionsCompanion.insert(
        id: id,
        userId: Value(userId),
        projectId: 'proj-1',
        genreId: 'genre-1',
        startedAt: startedAt,
        status: Value(status),
        segmentPathsJson: segmentPaths.isEmpty
            ? const Value.absent()
            : Value(jsonEncode(segmentPaths)),
        totalDurationSeconds: Value(totalDurationSeconds),
        lastSegmentIndex: Value(lastSegmentIndex),
      ),
    );
  }

  group('RecordingSessionRepository.findCrashedSessions', () {
    test('returns only crashed sessions ordered by startedAt desc', () async {
      await seedSession(
        id: 'older-crashed',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 10, 9, 0),
        segmentPaths: ['/p1.wav'],
      );
      await seedSession(
        id: 'completed',
        status: 'completed',
        startedAt: DateTime(2026, 5, 11),
        segmentPaths: ['/p2.wav'],
      );
      await seedSession(
        id: 'newer-crashed',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 12, 14, 0),
        segmentPaths: ['/p3.wav'],
      );
      await seedSession(
        id: 'someone-elses',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 13),
        segmentPaths: ['/p4.wav'],
        userId: 'user-b',
      );

      final result = await repo.findCrashedSessions('user-a');
      expect(result.map((s) => s.id).toList(), [
        'newer-crashed',
        'older-crashed',
      ]);
    });
  });

  group('RecordingSessionRepository.markActive', () {
    test('flips a crashed session back to active', () async {
      await seedSession(
        id: 'sess-1',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 12),
      );

      await repo.markActive('sess-1');

      final session = await repo.getById('sess-1');
      expect(session?.status, 'active');
    });
  });

  group('RecoveryCoordinator', () {
    test('scanOnStartup marks active sessions as crashed', () async {
      await seedSession(
        id: 'orphaned',
        status: 'active',
        startedAt: DateTime(2026, 5, 12),
        segmentPaths: ['/p.wav'],
      );

      final coordinator = container.read(recoveryCoordinatorProvider);
      await coordinator.scanOnStartup();

      final session = await repo.getById('orphaned');
      expect(session?.status, 'crashed');
    });

    test(
      'scanOnStartup clears the RecordingActiveFlag left over from a crashed run',
      () async {
        SharedPreferences.setMockInitialValues({
          RecordingConfig.recordingActiveFlagKey: true,
        });
        await seedSession(
          id: 'orphaned',
          status: 'active',
          startedAt: DateTime(2026, 5, 12),
          segmentPaths: ['/p.wav'],
        );

        final coordinator = container.read(recoveryCoordinatorProvider);
        await coordinator.scanOnStartup();

        expect(await const RecordingActiveFlag().read(), isFalse);
      },
    );

    test(
      'scanOnStartup still clears the flag even if segment repair throws',
      () async {
        // Regression: previously the flag was cleared after the per-session
        // loop, so any throw from _repairInFlightSegments or markCrashed left
        // the flag stuck = true, blocking every subsequent upload silently.
        SharedPreferences.setMockInitialValues({
          RecordingConfig.recordingActiveFlagKey: true,
        });
        await seedSession(
          id: 'orphaned-throws',
          status: 'active',
          startedAt: DateTime(2026, 5, 12),
          segmentPaths: ['/p.wav'],
        );

        final tempDir = await Directory.systemTemp.createTemp(
          'eng48_scan_throw_',
        );
        // Write a segment file so the candidates loop has something to walk.
        final segPath = SegmentPaths.forSegment(
          tempDir.path,
          'orphaned-throws',
          0,
        );
        await File(segPath).writeAsBytes(List<int>.filled(64, 0));

        final throwingContainer = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            recoveryCoordinatorProvider.overrideWith(
              (ref) => RecoveryCoordinator(
                ref,
                disk: RecoveryDisk(
                  wavRepair: _ThrowingWavHeaderRepair(),
                  documentsPath: () async => tempDir.path,
                ),
              ),
            ),
          ],
        );
        addTearDown(() async {
          throwingContainer.dispose();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final coordinator = throwingContainer.read(recoveryCoordinatorProvider);
        await expectLater(coordinator.scanOnStartup(), throwsA(anything));

        expect(
          await const RecordingActiveFlag().read(),
          isFalse,
          reason: 'flag must clear even when repair throws',
        );
      },
    );

    test('refresh populates interruptedSessionsProvider with crashed sessions '
        'having at least one segment', () async {
      await seedSession(
        id: 'with-segments',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 12),
        segmentPaths: ['/a.wav', '/b.wav'],
        totalDurationSeconds: 120.0,
        lastSegmentIndex: 1,
      );
      await seedSession(
        id: 'no-segments',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 11),
      );

      final coordinator = container.read(recoveryCoordinatorProvider);
      await coordinator.refresh();

      final list = container.read(interruptedSessionsProvider);
      expect(list.length, 1);
      expect(list.first.sessionId, 'with-segments');
      expect(list.first.segmentCount, 2);
      expect(list.first.projectId, 'proj-1');
      expect(list.first.totalDuration, const Duration(seconds: 120));

      final noSegments = await repo.getById('no-segments');
      expect(
        noSegments?.status,
        'discarded',
        reason: 'zero-segment crashed sessions should be auto-discarded',
      );
    });

    group('a take whose send stopped in the browser', () {
      tearDown(pumpEventQueue);

      Future<void> keptAt(String key) async {
        await repo.insertSession(
          RecordingSessionsCompanion.insert(
            id: 'sess-1',
            userId: const Value('user-a'),
            projectId: 'proj-1',
            genreId: 'genre-1',
            startedAt: DateTime(2026, 12, 9),
            status: const Value('crashed'),
            finalizedAudioPath: Value(key),
          ),
        );
      }

      Future<void> stoppedSend(String key, {String projectId = 'proj-1'}) => db
          .into(db.localRecordings)
          .insert(
            LocalRecordingsCompanion.insert(
              id: 'row-1',
              projectId: projectId,
              genreId: 'genre-1',
              localFilePath: key,
              uploadStatus: const Value('web_uploading'),
              serverId: const Value('srv-1'),
              userId: const Value('user-a'),
              recordedAt: DateTime(2026, 12, 9),
            ),
          );

      List<String> unsaved() => container
          .read(interruptedSessionsProvider)
          .map((s) => s.sessionId)
          .toList();

      test('is not offered as unsaved while its send waits', () async {
        await keptAt('web_record_1.webm');
        await stoppedSend('web_record_1.webm');

        await container.read(recoveryCoordinatorProvider).refresh();

        expect(unsaved(), isEmpty);
      });

      test('stays offered when its stopped send is in another project, where '
          'nothing lists it', () async {
        await keptAt('web_record_1.webm');
        await stoppedSend('web_record_1.webm', projectId: 'proj-2');

        await container.read(recoveryCoordinatorProvider).refresh();

        expect(unsaved(), ['sess-1']);
      });

      test('moves to the other list, with no refresh asked for, when the '
          'active project becomes the one of its stopped send', () async {
        await keptAt('web_record_1.webm');
        await stoppedSend('web_record_1.webm', projectId: 'proj-2');
        await container.read(recoveryCoordinatorProvider).refresh();
        expect(unsaved(), ['sess-1']);
        await pumpEventQueue();

        container.read(_activeProject.notifier).state = _project('proj-2');
        await pumpEventQueue();

        expect(unsaved(), isEmpty);
      });

      test('is offered when no send is waiting for it', () async {
        await keptAt('web_record_1.webm');
        await stoppedSend('web_record_2.webm');

        await container.read(recoveryCoordinatorProvider).refresh();

        expect(unsaved(), ['sess-1']);
      });
    });

    test('each person sees only their own unsaved recordings, and nobody '
        'signed in sees none', () async {
      await seedSession(
        id: 'of-a',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 12),
        segmentPaths: ['/a.wav'],
      );
      await seedSession(
        id: 'of-b',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 11),
        segmentPaths: ['/b.wav'],
        userId: 'user-b',
      );
      final auth = container.read(authNotifierProvider.notifier) as SignedInAs;
      List<String> unsaved() => container
          .read(interruptedSessionsProvider)
          .map((s) => s.sessionId)
          .toList();

      await container.read(recoveryCoordinatorProvider).refresh();
      expect(unsaved(), ['of-a']);

      auth.switchTo('user-b');
      await pumpEventQueue();
      expect(unsaved(), ['of-b']);

      auth.signOut();
      await pumpEventQueue();
      expect(unsaved(), isEmpty);
    });

    test('a session with no owner shows up for who signs in once the claim '
        'gives it to them', () async {
      await seedSession(
        id: 'unowned',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 12),
        segmentPaths: ['/u.wav'],
        userId: null,
      );
      final slowClaim = _SlowClaim(db);
      final signingIn = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          signedInAs('user-a'),
          recordingSessionRepositoryProvider.overrideWithValue(slowClaim),
        ],
      );
      addTearDown(signingIn.dispose);
      final auth = signingIn.read(authNotifierProvider.notifier) as SignedInAs;
      auth.signOut();
      await signingIn.read(recoveryCoordinatorProvider).refresh();

      auth.switchTo('user-a');
      await pumpEventQueue();
      slowClaim.gate.complete();
      await signingIn.read(unownedPendingClaimProvider.future);
      await pumpEventQueue();

      expect(
        signingIn.read(interruptedSessionsProvider).map((s) => s.sessionId),
        ['unowned'],
      );
    });

    test('a list still loading for who left never replaces the list of who '
        'signed in', () async {
      await seedSession(
        id: 'of-a',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 12),
        segmentPaths: ['/a.wav'],
      );
      await seedSession(
        id: 'of-b',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 11),
        segmentPaths: ['/b.wav'],
        userId: 'user-b',
      );
      final slowForA = _SlowForA(db);
      final switching = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          signedInAs('user-a'),
          recordingSessionRepositoryProvider.overrideWithValue(slowForA),
        ],
      );
      addTearDown(switching.dispose);

      final loadingForA = switching.read(recoveryCoordinatorProvider).refresh();
      (switching.read(authNotifierProvider.notifier) as SignedInAs).switchTo(
        'user-b',
      );
      await pumpEventQueue();
      slowForA.gate.complete();
      await loadingForA;

      expect(
        switching.read(interruptedSessionsProvider).map((s) => s.sessionId),
        ['of-b'],
      );
    });

    test('refresh sorts sessions by startedAt desc', () async {
      await seedSession(
        id: 'old',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 10, 8, 0),
        segmentPaths: ['/o.wav'],
      );
      await seedSession(
        id: 'new',
        status: 'crashed',
        startedAt: DateTime(2026, 5, 12, 17, 0),
        segmentPaths: ['/n.wav'],
      );

      final coordinator = container.read(recoveryCoordinatorProvider);
      await coordinator.refresh();

      final list = container.read(interruptedSessionsProvider);
      expect(list.map((s) => s.sessionId).toList(), ['new', 'old']);
    });

    test(
      'refresh does not throw when the provider is disposed mid-await (ENG-140 F22)',
      () async {
        final gated = _GatedRepo(db);
        final disposableContainer = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            signedInAs('user-a'),
            recordingSessionRepositoryProvider.overrideWithValue(gated),
          ],
        );

        final coordinator = disposableContainer.read(
          recoveryCoordinatorProvider,
        );
        // Suspends inside findCrashedSessions; dispose the provider before it
        // resumes so the post-await write would hit a torn-down ref.
        final future = coordinator.refresh();
        disposableContainer.dispose();
        gated.gate.complete();

        await expectLater(future, completes);
      },
    );
  });

  group('RecoveryCoordinator filesystem rescue (ENG-51)', () {
    late Directory tempDir;
    late ProviderContainer fsContainer;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('eng51_recovery_');
      fsContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          signedInAs('user-a'),
          recoveryCoordinatorProvider.overrideWith(
            (ref) => RecoveryCoordinator(
              ref,
              disk: RecoveryDisk(
                wavRepair: _FakeWavHeaderRepair(),
                documentsPath: () async => tempDir.path,
              ),
            ),
          ),
        ],
      );
    });

    tearDown(() async {
      fsContainer.dispose();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    Future<File> writeSegmentFile(String sessionId, int index) async {
      final path = SegmentPaths.forSegment(tempDir.path, sessionId, index);
      final file = File(path);
      // _FakeWavHeaderRepair only cares about existence + non-zero length.
      await file.writeAsBytes(List<int>.filled(64, 0));
      return file;
    }

    test('with someone else signed in, every sweep leaves the recorder\'s '
        'session and its audio on the device', () async {
      final segments = [
        (await writeSegmentFile('of-a', 0)).path,
        (await writeSegmentFile('of-a', 1)).path,
      ];
      await seedSession(
        id: 'of-a',
        status: 'active',
        startedAt: DateTime(2026, 5, 12),
        segmentPaths: segments,
        lastSegmentIndex: 1,
      );
      (fsContainer.read(authNotifierProvider.notifier) as SignedInAs).switchTo(
        'user-b',
      );

      await fsContainer.read(recoveryCoordinatorProvider).scanOnStartup();

      final row = await repo.getById('of-a');
      expect(row?.status, 'crashed');
      expect(row?.userId, 'user-a');
      expect(repo.decodeSegmentPaths(row!), segments);
      for (final path in segments) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
      expect(fsContainer.read(interruptedSessionsProvider), isEmpty);
    });

    test(
      'refresh rescues crashed session with empty DB paths but orphan files on disk',
      () async {
        // Simulates: _stopNative caught a finish() exception before any
        // appendSegment landed. DB row has segmentPathsJson=[], but the WAV
        // segments are still on the filesystem.
        await seedSession(
          id: 'sess-empty-with-disk',
          status: 'crashed',
          startedAt: DateTime(2026, 5, 15),
          lastSegmentIndex: -1,
        );
        await writeSegmentFile('sess-empty-with-disk', 0);
        await writeSegmentFile('sess-empty-with-disk', 1);

        final coordinator = fsContainer.read(recoveryCoordinatorProvider);
        await coordinator.refresh();

        final list = fsContainer.read(interruptedSessionsProvider);
        expect(list.map((s) => s.sessionId), contains('sess-empty-with-disk'));
        expect(
          list
              .firstWhere((s) => s.sessionId == 'sess-empty-with-disk')
              .segmentCount,
          2,
        );

        final session = await repo.getById('sess-empty-with-disk');
        expect(
          session?.status,
          'crashed',
          reason: 'rescued session stays crashed so the banner keeps showing',
        );
      },
    );

    test(
      'refresh still discards crashed sessions when no orphan files exist',
      () async {
        await seedSession(
          id: 'sess-truly-empty',
          status: 'crashed',
          startedAt: DateTime(2026, 5, 15),
        );

        final coordinator = fsContainer.read(recoveryCoordinatorProvider);
        await coordinator.refresh();

        final list = fsContainer.read(interruptedSessionsProvider);
        expect(
          list.map((s) => s.sessionId),
          isNot(contains('sess-truly-empty')),
        );

        final session = await repo.getById('sess-truly-empty');
        expect(session?.status, 'discarded');
      },
    );

    test(
      'scanOnStartup sweep promotes completed-without-localrecording to crashed',
      () async {
        // Daniel's scenario: _stopNative returned null, SegmentedRecorder.finish
        // marked the session completed, no LocalRecording was ever saved, but
        // 30 segments worth of WAV are still on disk.
        await seedSession(
          id: 'sess-orphan-completed',
          status: 'completed',
          startedAt: DateTime(2026, 5, 15),
          lastSegmentIndex: -1,
        );
        await writeSegmentFile('sess-orphan-completed', 0);
        await writeSegmentFile('sess-orphan-completed', 1);

        final coordinator = fsContainer.read(recoveryCoordinatorProvider);
        await coordinator.scanOnStartup();

        final session = await repo.getById('sess-orphan-completed');
        expect(
          session?.status,
          'crashed',
          reason: 'session is now eligible for the unsaved-recordings banner',
        );

        final list = fsContainer.read(interruptedSessionsProvider);
        expect(list.map((s) => s.sessionId), contains('sess-orphan-completed'));
      },
    );

    test(
      'sweep does NOT promote completed sessions that have a LocalRecording',
      () async {
        await seedSession(
          id: 'sess-saved',
          status: 'completed',
          startedAt: DateTime(2026, 5, 15),
        );
        await writeSegmentFile('sess-saved', 0);

        // Simulate the user pressed Save: a LocalRecording row exists whose
        // localFilePath embeds the session id (the finalize output naming
        // convention used by the recording feature).
        await db
            .into(db.localRecordings)
            .insert(
              LocalRecordingsCompanion.insert(
                id: 'rec-1',
                projectId: 'proj-1',
                genreId: 'genre-1',
                localFilePath: '/tmp/recording_sess-saved.m4a',
                recordedAt: DateTime(2026, 5, 15),
              ),
            );

        final coordinator = fsContainer.read(recoveryCoordinatorProvider);
        await coordinator.scanOnStartup();

        final session = await repo.getById('sess-saved');
        expect(
          session?.status,
          'completed',
          reason: 'session was successfully saved; sweep must not touch it',
        );
      },
    );

    test(
      'sweep does NOT promote completed sessions without orphan segments',
      () async {
        await seedSession(
          id: 'sess-clean-completed',
          status: 'completed',
          startedAt: DateTime(2026, 5, 15),
        );
        // No segment files written.

        final coordinator = fsContainer.read(recoveryCoordinatorProvider);
        await coordinator.scanOnStartup();

        final session = await repo.getById('sess-clean-completed');
        expect(session?.status, 'completed');
      },
    );
  });
}

class _FakeWavHeaderRepair extends WavHeaderRepair {
  @override
  Future<WavRepairResult?> repair(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return null;
    final size = await file.length();
    if (size == 0) return null;
    return WavRepairResult(
      duration: const Duration(seconds: 30),
      fileSize: size,
    );
  }
}

class _ThrowingWavHeaderRepair extends WavHeaderRepair {
  @override
  Future<WavRepairResult?> repair(String filePath) async {
    throw StateError('simulated repair failure');
  }
}

class _SlowClaim extends RecordingSessionRepository {
  _SlowClaim(super.db);

  final Completer<void> gate = Completer<void>();

  @override
  Future<void> claimUnowned(String userId) async {
    await gate.future;
    await super.claimUnowned(userId);
  }
}

class _SlowForA extends RecordingSessionRepository {
  _SlowForA(super.db);

  final Completer<void> gate = Completer<void>();

  @override
  Future<List<RecordingSession>> findCrashedSessions(
    String userId, {
    String? activeProjectId,
  }) async {
    if (userId == 'user-a') await gate.future;
    return super.findCrashedSessions(userId, activeProjectId: activeProjectId);
  }
}

class _GatedRepo extends RecordingSessionRepository {
  _GatedRepo(super.db);

  final Completer<void> gate = Completer<void>();

  @override
  Future<List<RecordingSession>> findCrashedSessions(
    String userId, {
    String? activeProjectId,
  }) async {
    await gate.future;
    return const [];
  }
}
