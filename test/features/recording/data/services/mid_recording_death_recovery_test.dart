import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/data/services/recovery_disk.dart';
import 'package:oral_collector/features/recording/data/services/segment_paths.dart';
import 'package:oral_collector/features/recording/data/services/segmented_recorder.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/signed_in.dart';

class _MockAudioRecorder extends Mock implements AudioRecorder {}

class _FakeRecordConfig extends Fake implements RecordConfig {}

class _StubStorageGuard extends StorageGuard {
  @override
  Future<StorageCheck<DuringSeverity>> checkDuring() async =>
      const StorageCheck<DuringSeverity>(
        severity: DuringSeverity.ok,
        freeBytes: 1024 * 1024 * 1024,
        estimatedSeconds: 999999,
      );
}

class _SecondAppendFails extends RecordingSessionRepository {
  _SecondAppendFails(super.db);

  var _appends = 0;

  @override
  Future<void> appendSegment(
    String sessionId,
    String path,
    double segmentDurationSeconds,
  ) async {
    _appends++;
    if (_appends == 2) throw const FileSystemException('disk full');
    await super.appendSegment(sessionId, path, segmentDurationSeconds);
  }
}

const int _bytesPerSecond = 16000 * 2;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(_FakeRecordConfig());
    registerFallbackValue(Duration.zero);
  });

  late Directory docs;
  late AppDatabase db;
  late RecordingSessionRepository repo;
  late ProviderContainer container;
  late _MockAudioRecorder mockRecorder;
  late StreamController<Uint8List> pcm;
  late SegmentedRecorder rec;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    docs = await Directory.systemTemp.createTemp('eng408_death_');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RecordingSessionRepository(db);
    container = ProviderContainer(
      overrides: [
        signedInAs('user-a'),
        appDatabaseProvider.overrideWithValue(db),
        recoveryCoordinatorProvider.overrideWith(
          (ref) => RecoveryCoordinator(
            ref,
            disk: RecoveryDisk(documentsPath: () async => docs.path),
          ),
        ),
      ],
    );

    mockRecorder = _MockAudioRecorder();
    pcm = StreamController<Uint8List>.broadcast();
    when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
    when(
      () => mockRecorder.startStream(any()),
    ).thenAnswer((_) async => pcm.stream);
    when(
      () => mockRecorder.onAmplitudeChanged(any()),
    ).thenAnswer((_) => const Stream<Amplitude>.empty());
    when(() => mockRecorder.stop()).thenAnswer((_) async => null);
    when(() => mockRecorder.dispose()).thenAnswer((_) async {});

    rec = SegmentedRecorder(
      sessionRepo: repo,
      storageGuard: _StubStorageGuard(),
      segmentDuration: const Duration(seconds: 1),
      recorderFactory: () => mockRecorder,
      docDirProvider: () async => docs.path,
      configureAudioSession: false,
    );
  });

  tearDown(() async {
    try {
      await rec.dispose();
    } catch (_) {}
    try {
      await pcm.close();
    } catch (_) {}
    container.dispose();
    await db.close();
    if (docs.existsSync()) docs.deleteSync(recursive: true);
  });

  Future<RecordingSession> waitForSegments(String id, int count) async {
    for (var attempt = 0; attempt < 300; attempt++) {
      final session = await repo.getById(id);
      if (session != null && repo.decodeSegmentPaths(session).length >= count) {
        return session;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('$id never reached $count finalized segments');
  }

  test(
    'ENG-408: a recording killed mid-session comes back whole — the rotating '
    'segment is repaired and attached, not lost',
    () async {
      await repo.insertSession(
        RecordingSessionsCompanion.insert(
          id: 'killed',
          userId: const Value('user-a'),
          projectId: 'proj-1',
          genreId: 'genre-1',
          startedAt: DateTime(2026, 8, 11),
        ),
      );
      await rec.startSession(sessionId: 'killed', amplitudeMapper: (_) => 0.0);

      // 3.5 s at 1 s per segment: three rotations land in the DB, the fourth
      // segment is still open when the process dies.
      const streamedBytes = _bytesPerSecond * 7 ~/ 2;
      final chunk = Uint8List(_bytesPerSecond ~/ 10);
      for (var written = 0; written < streamedBytes; written += chunk.length) {
        pcm.add(chunk);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
      }

      // Each rotation finalizes through SegmentedRecorder's internal chain —
      // an async sink close plus a SQLite append. Reading the row the instant
      // the loop ends races that chain: the third rotation is often still in
      // flight, and the test would be asserting how fast the machine is.
      // Wait for the three to land, so "killed after three rotations" is the
      // precondition rather than the coin flip.
      final duringDeath = await waitForSegments('killed', 3);

      // Process death: no finish(), no discard(). The session row stays
      // 'active' and the in-flight WAV keeps its zeroed header placeholders.
      expect(duringDeath.lastSegmentIndex, 2);

      // Next launch.
      await container.read(recoveryCoordinatorProvider).scanOnStartup();

      final recovered = await repo.getById('killed');
      final paths = repo.decodeSegmentPaths(recovered!);
      expect(recovered.status, 'crashed');
      expect(
        paths.length,
        4,
        reason: 'the segment that was rotating must be attached too',
      );
      expect(
        recovered.lastSegmentIndex,
        3,
        reason:
            'the index must advance past the repaired segment, otherwise the '
            'cleanup that runs when the user taps recover deletes it again',
      );
      expect(recovered.totalDurationSeconds, closeTo(3.5, 0.01));

      var recoveredPcm = 0;
      for (final p in paths) {
        recoveredPcm += await File(p).length() - 44;
      }
      expect(
        recoveredPcm,
        streamedBytes,
        reason: 'every captured byte survives the kill',
      );

      expect(
        container
            .read(interruptedSessionsProvider)
            .firstWhere((s) => s.sessionId == 'killed')
            .totalDuration,
        const Duration(milliseconds: 3500),
      );
    },
  );

  test('a segment whose append failed comes back once, in its place, and the '
      'one after it is not doubled', () async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await repo.insertSession(
      RecordingSessionsCompanion.insert(
        id: 'hole',
        userId: const Value('user-a'),
        projectId: 'proj-1',
        genreId: 'genre-1',
        startedAt: DateTime(2026, 12, 3),
      ),
    );
    final failing = SegmentedRecorder(
      sessionRepo: _SecondAppendFails(db),
      storageGuard: _StubStorageGuard(),
      segmentDuration: const Duration(seconds: 1),
      recorderFactory: () => mockRecorder,
      docDirProvider: () async => docs.path,
      configureAudioSession: false,
    );
    addTearDown(() async {
      try {
        await failing.dispose();
      } catch (_) {}
    });
    await failing.startSession(sessionId: 'hole', amplitudeMapper: (_) => 0.0);

    const streamedBytes = _bytesPerSecond * 3;
    final chunk = Uint8List(_bytesPerSecond ~/ 10);
    for (var written = 0; written < streamedBytes; written += chunk.length) {
      pcm.add(chunk);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
    }
    await waitForSegments('hole', 2);

    await container.read(recoveryCoordinatorProvider).scanOnStartup();
    await container
        .read(recordingSessionNotifierProvider.notifier)
        .loadInterruptedSession('hole');

    final segments = [
      for (var i = 0; i < 3; i++) SegmentPaths.forSegment(docs.path, 'hole', i),
    ];
    expect(repo.decodeSegmentPaths((await repo.getById('hole'))!), segments);
    for (final segment in segments) {
      expect(File(segment).existsSync(), isTrue, reason: segment);
    }
  });

  test('continuing after a lost empty segment records after the last file, '
      'never over it', () async {
    Uint8List wav(int sample) {
      final bytes = Uint8List(44 + _bytesPerSecond);
      final data = bytes.buffer.asByteData();
      bytes.setAll(0, 'RIFF'.codeUnits);
      bytes.setAll(8, 'WAVEfmt '.codeUnits);
      data.setUint32(16, 16, Endian.little);
      data.setUint16(20, 1, Endian.little);
      data.setUint16(22, 1, Endian.little);
      data.setUint32(24, 16000, Endian.little);
      data.setUint32(28, _bytesPerSecond, Endian.little);
      data.setUint16(32, 2, Endian.little);
      data.setUint16(34, 16, Endian.little);
      bytes.setAll(36, 'data'.codeUnits);
      for (var i = 44; i < bytes.length; i += 2) {
        data.setInt16(i, sample, Endian.little);
      }
      return bytes;
    }

    String segment(int index) =>
        SegmentPaths.forSegment(docs.path, 'gap', index);
    final third = wav(7);
    await File(segment(0)).writeAsBytes(wav(5));
    await File(segment(1)).writeAsBytes(Uint8List(44));
    await File(segment(2)).writeAsBytes(third);
    await repo.insertSession(
      RecordingSessionsCompanion.insert(
        id: 'gap',
        userId: const Value('user-a'),
        projectId: 'proj-1',
        genreId: 'genre-1',
        startedAt: DateTime(2026, 12, 3),
        segmentPathsJson: Value('["${segment(0)}","${segment(2)}"]'),
        totalDurationSeconds: const Value(2),
        lastSegmentIndex: const Value(1),
      ),
    );

    await container.read(recoveryCoordinatorProvider).scanOnStartup();
    final recovered = repo.decodeSegmentPaths((await repo.getById('gap'))!);
    expect(recovered, [segment(0), segment(2)]);

    await rec.startSession(
      sessionId: 'gap',
      amplitudeMapper: (_) => 0.0,
      resumeFromPaths: recovered,
      resumeFromDuration: const Duration(seconds: 2),
    );
    final chunk = Uint8List(_bytesPerSecond ~/ 10);
    for (var written = 0; written < _bytesPerSecond; written += chunk.length) {
      pcm.add(chunk);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
    }
    await waitForSegments('gap', 3);

    expect(await File(segment(2)).readAsBytes(), third);
    expect(repo.decodeSegmentPaths((await repo.getById('gap'))!), [
      segment(0),
      segment(2),
      segment(3),
    ]);
  });
}
