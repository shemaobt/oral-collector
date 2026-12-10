/// ENG-521: audio nobody saved stays reachable, and audio the person asked to
/// delete goes.
///
/// ENG-420 established that a session still holding finalized audio never
/// reaches `discarded` — no sweep queries that status, so a row that lands
/// there takes its recording out of reach for good. Two paths on the session
/// notifier never got the guard: resuming a session whose segments are gone,
/// and abandoning a resumed one. Both wrote the terminal status without ever
/// asking about the anchor.
///
/// Every case seeds a real session row and real files, drives the real public
/// entry point, and observes the two things the person can see: whether the
/// recording is still offered in the unsaved list, and whether its audio is
/// still on disk. None of them asserts which status was written — the guard can
/// change shape without rewriting the tests.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/platform/file_ops.dart' as file_ops;
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_concat_service.dart';
import 'package:oral_collector/features/recording/data/services/recording_finalization_service.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/data/services/recovery_disk.dart';
import 'package:oral_collector/features/recording/data/services/segment_paths.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/reported_sessions.dart';
import '../../../../support/signed_in.dart';

class _FakeRecordPlatform implements RecordPlatform {
  _FakeRecordPlatform(this._pcm);

  final Stream<Uint8List> _pcm;

  @override
  Future<void> create(String recorderId) async {}

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      true;

  @override
  Future<Stream<Uint8List>> startStream(
    String recorderId,
    RecordConfig config,
  ) async => _pcm;

  @override
  Stream<RecordState> onStateChanged(String recorderId) => const Stream.empty();

  @override
  Future<String?> stop(String recorderId) async => null;

  @override
  Future<bool> isRecording(String recorderId) async => false;

  @override
  Future<void> dispose(String recorderId) async {}

  @override
  Future<void> cancel(String recorderId) async {}

  @override
  RecordIos? getIos(String recorderId) => null;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _ByteCopyConcat implements RecordingConcatService {
  @override
  Future<String?> concatSegments({
    required List<String> segmentPaths,
    required String outputPath,
  }) async {
    final out = File(outputPath).openSync(mode: FileMode.write);
    try {
      for (final path in segmentPaths) {
        out.writeFromSync(await File(path).readAsBytes());
      }
    } finally {
      out.closeSync();
    }
    return outputPath;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late AppDatabase db;
  late RecordingSessionRepository sessions;
  late ProviderContainer container;

  /// Set inside a test to drive a delete that refuses; null keeps the real one.
  Future<void> Function(String path)? deleteOverride;
  late bool joinFails;
  late ReportedSessions reported;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    docs = await Directory.systemTemp.createTemp('eng521_');

    // The anchor is resolved by basename in the current documents directory,
    // so the production lookup has to land in this temp directory too.
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    const notifications = MethodChannel(
      'dexterous.com/flutter/local_notifications',
    );
    messenger.setMockMethodCallHandler(
      notifications,
      (call) async => call.method == 'initialize' ? true : null,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(notifications, null));
    AndroidFlutterLocalNotificationsPlugin.registerWith();

    db = AppDatabase.forTesting(NativeDatabase.memory());
    sessions = RecordingSessionRepository(db);
    deleteOverride = null;
    joinFails = false;
    reported = ReportedSessions();
    container = ProviderContainer(
      overrides: [
        signedInAs('user-a'),
        errorReporterProvider.overrideWithValue(reported),
        appDatabaseProvider.overrideWithValue(db),
        recoveryCoordinatorProvider.overrideWith(
          (ref) => RecoveryCoordinator(
            ref,
            disk: RecoveryDisk(documentsPath: () async => docs.path),
          ),
        ),
        deleteFileProvider.overrideWithValue(
          (path) => (deleteOverride ?? file_ops.deleteFile)(path),
        ),
        isWebPlatformProvider.overrideWithValue(false),
        recordingFinalizationServiceProvider.overrideWithValue(
          RecordingFinalizationService(
            concat: _ByteCopyConcat(),
            documentsDirFn: () async => joinFails
                ? throw const FileSystemException('no room for the join')
                : docs,
            compressFn: (src, dst) async {
              await File(dst).writeAsBytes(await File(src).readAsBytes());
              return true;
            },
          ),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (docs.existsSync()) docs.deleteSync(recursive: true);
  });

  String anchorFor(String sessionId) => '${docs.path}/recording_$sessionId.m4a';

  /// A session sitting in the unsaved list. [anchorPath] is the finalized audio
  /// the row points at; [segmentsOnDisk] whether the source segments the
  /// resume would rebuild from survived.
  Future<void> seedCrashedSession(
    String sessionId, {
    String? anchorPath,
    bool segmentsOnDisk = false,
    int segmentCount = 1,
  }) async {
    final paths = <String>[];
    for (var i = 0; i < segmentCount; i++) {
      final path = SegmentPaths.forSegment(docs.path, sessionId, i);
      paths.add(path);
      if (segmentsOnDisk) await File(path).writeAsString('segment $i');
    }
    await sessions.insertSession(
      RecordingSessionsCompanion.insert(
        id: sessionId,
        userId: const Value('user-a'),
        projectId: 'proj-1',
        genreId: 'genre-1',
        startedAt: DateTime(2026, 8, 20),
        status: const Value('active'),
        segmentPathsJson: Value(jsonEncode(paths)),
        totalDurationSeconds: const Value(1080.0),
        lastSegmentIndex: Value(segmentCount - 1),
      ),
    );
    if (anchorPath != null) {
      await File(anchorPath).writeAsString('finished audio');
      // Reached through the repository call production uses, so the row is
      // built the way production builds it.
      await sessions.completeWithFinalizedAudio(
        sessionId,
        filePath: anchorPath,
        durationSeconds: 1080.0,
      );
    }
    await sessions.markCrashed(sessionId);
  }

  RecordingSessionNotifier sessionNotifier() =>
      container.read(recordingSessionNotifierProvider.notifier);

  InterruptedSessionsNotifier interruptedNotifier() =>
      container.read(interruptedSessionsNotifierProvider.notifier);

  List<String> unsavedIds() => container
      .read(interruptedSessionsProvider)
      .map((s) => s.sessionId)
      .toList();

  group('ENG-521: discarding keeps audio nobody saved', () {
    test('resuming a session whose segments are gone does not swallow its '
        'audio', () async {
      // The session the startup sweep surfaces: 18 minutes of finished audio on
      // disk and not one source segment left. Tapping "resume" cannot rebuild
      // anything, but the recording has to stay on offer.
      await seedCrashedSession(
        'sess-resume',
        anchorPath: anchorFor('sess-resume'),
      );

      final resumed = await sessionNotifier().loadInterruptedSession(
        'sess-resume',
      );

      expect(resumed, isTrue, reason: 'it goes on from its finished audio');
      expect(unsavedIds(), contains('sess-resume'));
      expect(File(anchorFor('sess-resume')).existsSync(), isTrue);
    });

    test('abandoning a resumed session does not swallow its audio', () async {
      // Reaching the abandon path needs a session that could be resumed, so the
      // segments are on disk; what makes it the same case is the anchor the
      // path never reads.
      await seedCrashedSession(
        'sess-abandon',
        anchorPath: anchorFor('sess-abandon'),
        segmentsOnDisk: true,
      );
      expect(
        await sessionNotifier().loadInterruptedSession('sess-abandon'),
        isTrue,
      );

      await sessionNotifier().discardRecording();

      expect(unsavedIds(), contains('sess-abandon'));
      expect(File(anchorFor('sess-abandon')).existsSync(), isTrue);
    });

    test('discarding on purpose still deletes the audio and clears the '
        'session', () async {
      // The net under the fix: the obvious guard — never discard while the
      // anchor column is set — would turn this path into never-discards, and
      // the app would pile up dead sessions nothing ever cleans.
      await seedCrashedSession(
        'sess-discard',
        anchorPath: anchorFor('sess-discard'),
        segmentsOnDisk: true,
      );

      await interruptedNotifier().discard('sess-discard');

      expect(File(anchorFor('sess-discard')).existsSync(), isFalse);
      expect(unsavedIds(), isNot(contains('sess-discard')));
    });

    test('a session holding no audio at all is still cleared', () async {
      // No anchor, no surviving segment: there is nothing to keep reachable,
      // and leaving the row behind would just leak it.
      await seedCrashedSession('sess-empty');

      final resumed = await sessionNotifier().loadInterruptedSession(
        'sess-empty',
      );

      expect(resumed, isFalse);
      expect(unsavedIds(), isNot(contains('sess-empty')));
    });

    test(
      'a delete that fails leaves the session reachable to try again',
      () async {
        await seedCrashedSession(
          'sess-stuck',
          anchorPath: anchorFor('sess-stuck'),
          segmentsOnDisk: true,
        );
        deleteOverride = (path) async =>
            throw const FileSystemException('refused');

        await interruptedNotifier().discard('sess-stuck');

        expect(unsavedIds(), contains('sess-stuck'));
        expect(File(anchorFor('sess-stuck')).existsSync(), isTrue);
      },
    );
  });

  group('ENG-3125: Descartar puts the recording in the trash', () {
    late StreamController<Uint8List> pcm;
    late RecordPlatform realPlatform;

    setUp(() {
      pcm = StreamController<Uint8List>.broadcast();
      realPlatform = RecordPlatform.instance;
      RecordPlatform.instance = _FakeRecordPlatform(pcm.stream);
    });

    tearDown(() async {
      RecordPlatform.instance = realPlatform;
      await pcm.close();
    });

    Future<String> recordThreeTwelve() async {
      await sessionNotifier().startRecording('gen_narrative', 'sub_genealogy');
      for (var i = 0; i < 192; i++) {
        pcm.add(Uint8List(32000)..fillRange(0, 32000, i % 251));
        await pumpEventQueue();
      }
      return container.read(recordingSessionNotifierProvider).sessionId!;
    }

    List<String> segmentsIn(Directory dir) => [
      for (final f in dir.listSync())
        if (f.path.endsWith('.wav')) p.basename(f.path),
    ];

    String original(File f) => p.basename(f.path).split('_').skip(2).join('_');

    List<File> trashed() => [
      for (final f in Directory('${docs.path}/.trash').listSync())
        if (f is File && f.path.endsWith('.wav')) f,
    ]..sort((a, b) => original(a).compareTo(original(b)));

    Future<void> discardsWholeAndGivesBack({
      bool paused = false,
      int taps = 1,
    }) async {
      final sessionId = await recordThreeTwelve();
      if (paused) await sessionNotifier().pauseRecording();
      final recorded = segmentsIn(docs)..sort();
      expect(recorded, hasLength(greaterThan(1)));

      final ids = await Future.wait([
        for (var i = 0; i < taps; i++) sessionNotifier().discardRecording(),
      ]);

      expect(ids.first, (sessionId: sessionId, newPart: false));
      expect(
        container.read(recordingSessionNotifierProvider).isInProgress,
        isFalse,
      );
      expect(segmentsIn(docs), isEmpty);
      expect(trashed().map(original), recorded);
      expect(unsavedIds(), isNot(contains(sessionId)));
      final joined = [for (final f in trashed()) ...f.readAsBytesSync()];

      final result = (await sessionNotifier().giveBackDiscarded(
        sessionId,
      )).form;

      expect(result?.durationSeconds, closeTo(192, 0.5));
      expect(
        listEquals(File(result!.filePath).readAsBytesSync(), joined),
        isTrue,
        reason: 'every recorded segment, once and in order',
      );
      expect(container.read(pendingRecordingDecisionProvider), same(result));
      expect(trashed(), isEmpty);
    }

    test('while recording, Descartar keeps every segment in the trash and '
        'Desfazer gives back the whole 3:12 waiting for its form', () async {
      await discardsWholeAndGivesBack();
    });

    test('a double tap on Descartar gives the recording back once', () async {
      await discardsWholeAndGivesBack(taps: 2);
    });

    test('while paused, Descartar and Desfazer behave the same', () async {
      await discardsWholeAndGivesBack(paused: true);
    });

    test('Desfazer while a second recording goes keeps the first in para '
        'salvar with every segment, and the second records on', () async {
      final first = await recordThreeTwelve();
      final recorded = segmentsIn(docs)..sort();
      await sessionNotifier().discardRecording();
      await sessionNotifier().startRecording('gen_narrative', 'sub_genealogy');
      final second = container.read(recordingSessionNotifierProvider).sessionId;

      final back = await sessionNotifier().giveBackDiscarded(first);

      expect(back.form, isNull);
      expect(back.keptForLater, isTrue);
      expect(container.read(pendingRecordingDecisionProvider), isNull);
      expect(unsavedIds(), contains(first));
      expect(segmentsIn(docs), containsAll(recorded));
      final going = container.read(recordingSessionNotifierProvider);
      expect(going.isRecording, isTrue);
      expect(going.sessionId, second);
      await sessionNotifier().stopRecording();
    });

    test('Desfazer whose join fails keeps the recording in para salvar and '
        'reports it', () async {
      final sessionId = await recordThreeTwelve();
      await sessionNotifier().discardRecording();
      joinFails = true;

      final back = await sessionNotifier().giveBackDiscarded(sessionId);

      expect(back.form, isNull);
      expect(unsavedIds(), contains(sessionId));
      expect(reported.errors, [isA<FileSystemException>()]);
    });

    test('without Desfazer the recording stays in the trash and out of '
        'para salvar', () async {
      final sessionId = await recordThreeTwelve();
      final recorded = segmentsIn(docs)..sort();

      await sessionNotifier().discardRecording();
      await container.read(recoveryCoordinatorProvider).refresh();

      expect(trashed().map(original), recorded);
      expect(container.read(pendingRecordingDecisionProvider), isNull);
      expect(unsavedIds(), isNot(contains(sessionId)));
    });
  });
}
