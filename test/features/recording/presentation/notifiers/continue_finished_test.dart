import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/observability/app_logger.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/platform/ffmpeg_ops.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_concat_service.dart';
import 'package:oral_collector/features/recording/data/services/recording_finalization_service.dart';
import 'package:oral_collector/features/recording/data/services/recording_trash.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/data/services/recovery_disk.dart';
import 'package:oral_collector/features/recording/data/services/segment_paths.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/signed_in.dart';
import '../../../../support/system_ffmpeg.dart';

class _FakeRecordPlatform implements RecordPlatform {
  _FakeRecordPlatform(this._pcm, {required this.permitted});

  final Stream<Uint8List> _pcm;
  final bool permitted;

  @override
  Future<void> create(String recorderId) async {}

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      permitted;

  int openings = 0;

  @override
  Future<Stream<Uint8List>> startStream(
    String recorderId,
    RecordConfig config,
  ) async {
    openings++;
    return _pcm;
  }

  @override
  Stream<RecordState> onStateChanged(String recorderId) => const Stream.empty();

  @override
  Future<bool> isRecording(String recorderId) async => true;

  @override
  Future<Amplitude> getAmplitude(String recorderId) async =>
      Amplitude(current: -30, max: -30);

  @override
  Future<String?> stop(String recorderId) async => null;

  bool disposeFails = false;

  @override
  Future<void> dispose(String recorderId) async {
    if (disposeFails) throw StateError('the recorder died');
  }

  @override
  Future<void> cancel(String recorderId) async {}

  @override
  RecordIos? getIos(String recorderId) => null;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _Disk extends RecoveryDisk {
  _Disk(String Function() docs) : super(documentsPath: () async => docs());

  Completer<void>? held;
  bool fails = false;

  @override
  Future<void> repairInFlightSegments(
    RecordingSession session,
    RecordingSessionRepository repo,
  ) async {
    await held?.future;
    if (fails) {
      fails = false;
      throw StateError('the disk died');
    }
    await super.repairInFlightSegments(session, repo);
  }
}

class _Failing extends RecordingSessionRepository {
  _Failing(super.db, {this.failing = 0, this.keepFails = false});

  final int failing;
  final bool keepFails;
  var _appends = 0;

  @override
  Future<void> keepJoined(
    String sessionId, {
    required String filePath,
    required double durationSeconds,
  }) async {
    if (keepFails) throw Exception('database or disk is full');
    await super.keepJoined(
      sessionId,
      filePath: filePath,
      durationSeconds: durationSeconds,
    );
  }

  @override
  Future<void> appendSegment(
    String sessionId,
    String path,
    double segmentDurationSeconds,
  ) async {
    if (++_appends == failing) throw const FileSystemException('disk full');
    await super.appendSegment(sessionId, path, segmentDurationSeconds);
  }
}

class _FullDisk extends RecordingFinalizationService {
  _FullDisk()
    : super(concat: RecordingConcatService(ffmpegExec: runSystemFFmpeg));

  @override
  Future<FinalizationOutcome?> finalize({
    required String sessionId,
    required List<String> segmentPaths,
    required Duration totalDuration,
    void Function(FinalizationStage stage)? onStage,
    bool deleteSources = true,
    String? finishedHead,
  }) async => throw const FileSystemException('disk full');
}

class _Reported implements ErrorReporter {
  final errors = <Object>[];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) => errors.add(error);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late AppDatabase db;
  late ProviderContainer container;
  late StreamController<Uint8List> pcm;
  late _Reported reported;
  late _FakeRecordPlatform microphone;
  late _Disk disk;
  final anchorsWhenDeleting = <String?>[];
  const paths = MethodChannel('plugins.flutter.io/path_provider');
  const notices = MethodChannel('dexterous.com/flutter/local_notifications');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  _FakeRecordPlatform useMicrophone({required bool permitted}) {
    final microphone = _FakeRecordPlatform(pcm.stream, permitted: permitted);
    RecordPlatform.instance = microphone;
    return microphone;
  }

  ProviderContainer start({
    bool compresses = true,
    String user = 'u1',
    bool diskFull = false,
    bool realJoin = false,
    int failingAppend = 2,
    Set<String> undeletable = const {},
    int freeBytes = 1 << 30,
    bool keepFails = false,
  }) => ProviderContainer(
    overrides: [
      if (diskFull || keepFails)
        recordingSessionRepositoryProvider.overrideWith(
          (ref) => _Failing(
            db,
            failing: diskFull ? failingAppend : 0,
            keepFails: keepFails,
          ),
        ),
      deleteFileProvider.overrideWithValue((path) async {
        final session = await (db.select(
          db.recordingSessions,
        )..where((t) => t.id.equals('s1'))).getSingleOrNull();
        anchorsWhenDeleting.add(session?.finalizedAudioPath);
        if (undeletable.contains(path)) {
          throw FileSystemException('cannot delete', path);
        }
        await File(path).delete();
      }),
      appDatabaseProvider.overrideWithValue(db),
      isWebPlatformProvider.overrideWithValue(false),
      signedInAs(user),
      recordingFinalizationServiceProvider.overrideWithValue(
        diskFull && !realJoin
            ? _FullDisk()
            : RecordingFinalizationService(
                concat: RecordingConcatService(ffmpegExec: runSystemFFmpeg),
                compressFn: (src, dst) async =>
                    compresses &&
                    await compressToM4a(src, dst, runner: runSystemFFmpeg),
              ),
      ),
      storageGuardProvider.overrideWithValue(
        StorageGuard(freeBytes: () async => freeBytes),
      ),
      recoveryCoordinatorProvider.overrideWith(
        (ref) => RecoveryCoordinator(ref, disk: disk),
      ),
    ],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    docs = await Directory.systemTemp.createTemp('eng3382_');
    pcm = StreamController<Uint8List>.broadcast();
    microphone = useMicrophone(permitted: true);
    reported = _Reported();
    anchorsWhenDeleting.clear();
    disk = _Disk(() => docs.path);
    installLogging(reporter: reported, level: Level.SEVERE);

    messenger
      ..setMockMethodCallHandler(paths, (_) async => docs.path)
      ..setMockMethodCallHandler(notices, (_) async => true);
    AndroidFlutterLocalNotificationsPlugin.registerWith();

    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = start();
  });

  tearDown(() async {
    container.dispose();
    await pumpEventQueue();
    Logger.root.clearListeners();
    await pcm.close();
    await db.close();
    if (docs.existsSync()) await docs.delete(recursive: true);
    messenger
      ..setMockMethodCallHandler(paths, null)
      ..setMockMethodCallHandler(notices, null);
  });

  RecordingSessionNotifier notifier() =>
      container.read(recordingSessionNotifierProvider.notifier);

  FinalizationErrorKind? failure() =>
      container.read(recordingSessionNotifierProvider).finalizationErrorKind;

  Future<RecordingSession?> row() =>
      container.read(recordingSessionRepositoryProvider).getById('s1');

  Future<String> keepFinished(
    String name,
    List<int> audio, {
    bool finished = true,
  }) async {
    final head = '${docs.path}/$name';
    File(head).writeAsBytesSync(audio);
    await db
        .into(db.recordingSessions)
        .insert(
          RecordingSessionsCompanion.insert(
            id: 's1',
            projectId: 'p1',
            genreId: 'gen_narrative',
            startedAt: DateTime(2026, 12, 2),
            userId: const Value('u1'),
            status: const Value('crashed'),
            totalDurationSeconds: const Value(2),
            segmentPathsJson: Value(jsonEncode(finished ? [] : [head])),
            finalizedAudioPath: Value(finished ? head : null),
            finalizedDurationSeconds: Value(finished ? 2 : null),
          ),
        );
    return head;
  }

  Future<void> goOnFor(int seconds) async {
    await notifier().loadInterruptedSession('s1');
    await notifier().resumeRecording();
    for (var i = 0; i < seconds; i++) {
      pcm.add(Uint8List(32000));
      await pumpEventQueue();
    }
  }

  Future<void> tone(String path) => runSystemFFmpeg(
    '-y -f lavfi -i "sine=frequency=440:duration=2" -ac 1 -ar 16000 "$path"',
  );

  Future<double> loudness(String path, String range) async {
    final cut = '${docs.path}/cut.wav';
    await runSystemFFmpeg('-y -i "$path" $range "$cut"');
    final db = await measuredMeanVolumeDb(cut);
    await File(cut).delete();
    return db;
  }

  for (final kind in ['recording_s1.m4a', 'concat_s1.wav', 'rec_s1_000.wav']) {
    test('going on from a finished $kind starts the time at its length and the '
        'stop gives one file of both lengths, its audio first, under the same '
        'recording', () async {
      final head = await keepFinished(kind, const []);
      await tone(head);
      expect(await notifier().loadInterruptedSession('s1'), isTrue);
      expect(
        container.read(recordingSessionNotifierProvider).elapsed,
        const Duration(seconds: 2),
      );
      await goOnFor(3);
      final result = await notifier().stopRecording();

      expect(result!.degraded, isFalse);
      expect(await measuredDurationSeconds(result.filePath), closeTo(5, 0.2));
      expect(await loudness(result.filePath, '-t 1.8'), greaterThan(-30));
      expect(await loudness(result.filePath, '-ss 2.4'), lessThan(-60));
      expect((await row())!.finalizedAudioPath, result.filePath);
      expect(File(head).existsSync(), isFalse);
      expect(docs.listSync().map((f) => f.path), [result.filePath]);
      expect(anchorsWhenDeleting, isNotEmpty);
      expect(anchorsWhenDeleting, everyElement(result.filePath));
    });
  }

  test('a blocked microphone at the tap leaves the finished recording as it '
      'was', () async {
    useMicrophone(permitted: false);
    final head = await keepFinished('recording_s1.m4a', utf8.encode('OLD'));
    final before = await row();

    await goOnFor(0);

    expect(notifier().isMicrophoneBlocked(), isTrue);
    expect(await row(), before);
    expect(File(head).readAsStringSync(), 'OLD');
  });

  test('«Descartar» before recording keeps a finished piece-named WAV in '
      '«Para salvar»', () async {
    final head = await keepFinished('rec_s1_000.wav', const []);
    await tone(head);

    await notifier().loadInterruptedSession('s1');
    await notifier().discardRecording();

    expect(File(head).existsSync(), isTrue);
    expect(container.read(interruptedSessionsProvider).single.sessionId, 's1');
  });

  test('«Parar» before recording, with the compression failing again, keeps '
      'the finished piece-named WAV as the recording', () async {
    container.dispose();
    container = start(compresses: false);
    final head = await keepFinished('rec_s1_000.wav', const []);
    await tone(head);

    await notifier().loadInterruptedSession('s1');
    final result = await notifier().stopRecording();

    expect(await measuredDurationSeconds(result!.filePath), closeTo(2, 0.1));
    expect(File(head).existsSync(), isTrue);
    expect((await row())!.finalizedAudioPath, result.filePath);
    expect(result.degraded, isTrue);
  });

  test('a recorder that dies at the stop still joins the new audio after the '
      'finished one, never over it', () async {
    final head = await keepFinished('recording_s1.m4a', const []);
    await tone(head);
    final microphone = useMicrophone(permitted: true);

    await goOnFor(3);
    microphone.disposeFails = true;
    final result = await notifier().stopRecording();

    expect(result!.degraded, isTrue);
    expect(await measuredDurationSeconds(result.filePath), closeTo(5, 0.2));
    expect(await loudness(result.filePath, '-t 1.8'), greaterThan(-30));
    expect(await loudness(result.filePath, '-ss 2.4'), lessThan(-60));
    expect((await row())!.finalizedAudioPath, result.filePath);
  });

  test('the app closed while going on: at the next start the recording is in '
      '«Para salvar» with both parts, and «Salvar» keeps all of it', () async {
    final head = await keepFinished('recording_s1.m4a', const []);
    await tone(head);
    await goOnFor(2);

    final next = start();
    addTearDown(next.dispose);
    await next.read(recoveryCoordinatorProvider).scanOnStartup();
    final kept = next.read(interruptedSessionsProvider).single;
    expect(kept.totalDuration, const Duration(seconds: 4));
    final saving = next.read(interruptedSessionsNotifierProvider.notifier);
    final result = await saving.save('s1');
    expect((await row())!.finalizedAudioPath, result!.filePath);
    expect(docs.listSync().map((f) => f.path), [result.filePath]);
    await saving.confirmRecovery(
      's1',
      keepPath: result.filePath,
      durationSeconds: result.durationSeconds,
    );

    expect(await measuredDurationSeconds(result.filePath), closeTo(4, 0.2));
    expect(await loudness(result.filePath, '-t 1.8'), greaterThan(-30));
    expect(await loudness(result.filePath, '-ss 2.4'), lessThan(-60));
    expect(File(head).existsSync(), isFalse);
    expect(anchorsWhenDeleting, isNotEmpty);
    expect(anchorsWhenDeleting, everyElement(result.filePath));
  });

  test('a recovery pass already running when going on from a finished '
      'recording leaves the new part in the recording', () async {
    final head = await keepFinished('recording_s1.m4a', const []);
    await tone(head);
    await notifier().loadInterruptedSession('s1');

    disk.held = Completer<void>();
    final recovering = container.read(recoveryCoordinatorProvider).refresh();
    final goingOn = notifier().resumeRecording();
    await pumpEventQueue();
    disk.held!.complete();
    await recovering;
    await goingOn;
    for (var i = 0; i < 2; i++) {
      pcm.add(Uint8List(32000));
      await pumpEventQueue();
    }
    final result = await notifier().stopRecording();

    expect(result, isNotNull);
    expect(await measuredDurationSeconds(result!.filePath), closeTo(4, 0.2));
    expect(await loudness(result.filePath, '-t 1.8'), greaterThan(-30));
    expect(await loudness(result.filePath, '-ss 2.4'), lessThan(-60));
  });

  Future<void> crashedWithNothing(String id) => db
      .into(db.recordingSessions)
      .insert(
        RecordingSessionsCompanion.insert(
          id: id,
          projectId: 'p1',
          genreId: 'gen_narrative',
          startedAt: DateTime(2026, 12, 1),
          userId: const Value('u1'),
          status: const Value('crashed'),
        ),
      );

  Future<RecordingSession?> waitingToGoOn() async {
    final head = await keepFinished('recording_s1.m4a', const []);
    await tone(head);
    await notifier().loadInterruptedSession('s1');
    await pumpEventQueue();
    await container.read(recoveryCoordinatorProvider).refresh();
    await crashedWithNothing('s2');
    disk.held = Completer<void>();
    return row();
  }

  final callingOff = <String, Future<void> Function()>{
    '«Voltar à lista»': () => notifier().cancelPendingResume(),
    '«Descartar»': () => notifier().discardRecording(),
  };
  for (final MapEntry(key: tap, value: callOff) in callingOff.entries) {
    test('$tap while going on is getting ready never opens the microphone '
        'and the recording in «Para salvar» as it was', () async {
      final before = await waitingToGoOn();

      final goingOn = notifier().resumeRecording();
      await pumpEventQueue();
      final leaving = callOff();
      await pumpEventQueue();
      disk.held!.complete();
      await goingOn;
      await leaving;

      expect(microphone.openings, 0);
      expect(await row(), before);
      expect(
        container.read(interruptedSessionsProvider).single.sessionId,
        's1',
      );
    });

    test('$tap while going on is getting ready, with the recovery pass '
        'failing, still leaves the recording as it was', () async {
      final before = await waitingToGoOn();
      disk.fails = true;

      final goingOn = notifier().resumeRecording();
      await pumpEventQueue();
      final leaving = callOff();
      await pumpEventQueue();
      disk.held!.complete();
      await expectLater(goingOn, throwsStateError);
      await leaving;

      expect(microphone.openings, 0);
      expect(
        container.read(recordingSessionNotifierProvider).isRecording,
        isFalse,
      );
      expect(await row(), before);
    });
  }

  test('«Parar» while going on is getting ready keeps the finished recording '
      'and never opens the microphone', () async {
    await waitingToGoOn();

    final goingOn = notifier().resumeRecording();
    await pumpEventQueue();
    final stopping = notifier().stopRecording();
    await pumpEventQueue();
    disk.held!.complete();
    await goingOn;
    final result = await stopping;

    expect(microphone.openings, 0);
    expect(await measuredDurationSeconds(result!.filePath), closeTo(2, 0.1));
    expect((await row())!.finalizedAudioPath, result.filePath);
  });

  test('a double tap on «Continuar» goes on once, and «Descartar» then drops '
      'only the new part', () async {
    final before = await waitingToGoOn();

    final first = notifier().resumeRecording();
    final second = notifier().resumeRecording();
    await pumpEventQueue();
    disk.held!.complete();
    await first;
    await second;
    for (var i = 0; i < 2; i++) {
      pcm.add(Uint8List(32000));
      await pumpEventQueue();
    }
    final discarded = await notifier().discardRecording();

    expect(discarded, (sessionId: 's1', newPart: true));
    expect(await row(), before);
    expect(container.read(interruptedSessionsProvider).single.sessionId, 's1');
  });

  test('a recovery pass that fails while going on is getting ready leaves the '
      'microphone closed and the recording as it was', () async {
    final before = await waitingToGoOn();
    disk.fails = true;
    disk.held!.complete();

    await expectLater(notifier().resumeRecording(), throwsStateError);

    expect(microphone.openings, 0);
    expect(await row(), before);
  });

  test('a join that fails leaves the finished file untouched, keeps the '
      'recording in «Para salvar» with it, and is reported once', () async {
    final head = await keepFinished('recording_s1.m4a', utf8.encode('OLD'));

    await goOnFor(2);
    final result = await notifier().stopRecording();

    expect(result, isNull);
    expect(
      container.read(recordingSessionNotifierProvider).lastStopError,
      isNotNull,
    );
    expect(File(head).readAsStringSync(), 'OLD');
    expect(failure(), FinalizationErrorKind.finalizationFailed);
    final kept = container.read(interruptedSessionsProvider).single;
    expect(kept.totalDuration, const Duration(seconds: 4));
    expect(reported.errors.whereType<JoinFailed>(), hasLength(1));
  });

  test('a recorder that dies with nothing to read back still says the audio '
      'is kept while «Para salvar» lists the earlier one', () async {
    await keepFinished('recording_s1.m4a', utf8.encode('OLD'));

    final microphone = useMicrophone(permitted: true);
    await goOnFor(0);
    microphone.disposeFails = true;
    messenger.setMockMethodCallHandler(
      paths,
      (_) async => throw PlatformException(code: 'no_documents'),
    );
    expect(await notifier().stopRecording(), isNull);

    expect(failure(), FinalizationErrorKind.finalizationFailed);
    expect(container.read(interruptedSessionsProvider).single.sessionId, 's1');
  });

  test('a join that fails on a recording «Para salvar» does not list says '
      'nothing was kept', () async {
    container.dispose();
    container = start(user: 'u2');
    await keepFinished('recording_s1.m4a', utf8.encode('OLD'));

    await goOnFor(2);
    expect(await notifier().stopRecording(), isNull);

    expect(failure(), FinalizationErrorKind.noSegments);
    expect(container.read(interruptedSessionsProvider), isEmpty);
  });

  test(
    '«Descartar» while going on from a finished recording drops only the '
    'new part: the recording stays as it was, nothing of it in the trash',
    () async {
      final head = await keepFinished('recording_s1.m4a', utf8.encode('OLD'));
      final before = await row();
      await goOnFor(2);

      final discarded = await notifier().discardRecording();

      expect(discarded, (sessionId: 's1', newPart: true));
      expect(await row(), before);
      expect(File(head).readAsStringSync(), 'OLD');
      final kept = container.read(interruptedSessionsProvider).single;
      expect(kept.totalDuration, const Duration(seconds: 2));
      final trash = Directory('${docs.path}/.trash').listSync();
      expect(
        trash.map((f) => f.path),
        everyElement(isNot(contains('recording_'))),
      );
    },
  );

  test('«Desfazer» gives back the new part, and «Salvar» keeps both', () async {
    final head = await keepFinished('recording_s1.m4a', const []);
    await tone(head);
    await goOnFor(2);
    final discarded = await notifier().discardRecording();

    expect(await notifier().giveBackNewPart(discarded!.sessionId), isTrue);
    final pieces = jsonDecode((await row())!.segmentPathsJson) as List;
    expect(pieces.first, head);
    expect(File('${pieces.last}').lengthSync(), 44 + 2 * 32000);

    final kept = container.read(interruptedSessionsProvider).single;
    expect(kept.totalDuration, const Duration(seconds: 4));
    final result = await container
        .read(interruptedSessionsNotifierProvider.notifier)
        .save('s1');
    expect(await measuredDurationSeconds(result!.filePath), closeTo(4, 0.2));
    expect(await loudness(result.filePath, '-t 1.8'), greaterThan(-30));
    expect(await loudness(result.filePath, '-ss 2.4'), lessThan(-60));
  });

  test('«Descartar» while going on from an interrupted recording still sends '
      'all of it to the trash', () async {
    final piece = await keepFinished(
      'rec_s1_000.wav',
      const [],
      finished: false,
    );
    await tone(piece);
    await goOnFor(2);

    final discarded = await notifier().discardRecording();

    expect(discarded, (sessionId: 's1', newPart: false));
    expect((await row())!.status, 'discarded');
    expect(File(piece).existsSync(), isFalse);
  });

  group('the startup scan, run late', () {
    Future<void> scan() =>
        container.read(recoveryCoordinatorProvider).scanOnStartup();

    Future<String> startNew() async {
      await notifier().startRecording('gen_narrative', '', projectId: 'p1');
      return container.read(recordingSessionNotifierProvider).sessionId!;
    }

    Future<void> speak(int seconds) async {
      for (var i = 0; i < seconds; i++) {
        pcm.add(Uint8List(32000));
        await pumpEventQueue();
      }
    }

    Future<RecordingSession?> rowOf(String id) =>
        container.read(recordingSessionRepositoryProvider).getById(id);

    Future<void> leftActiveByEarlierRun(String id) async {
      await tone(SegmentPaths.forSegment(docs.path, id, 0));
      await db
          .into(db.recordingSessions)
          .insert(
            RecordingSessionsCompanion.insert(
              id: id,
              projectId: 'p1',
              genreId: 'gen_narrative',
              startedAt: DateTime(2026, 12, 1),
              userId: const Value('u1'),
            ),
          );
    }

    test('leaves a recording started in this run going, and «Parar e salvar» '
        'keeps all its audio', () async {
      final id = await startNew();
      await speak(2);
      final before = await rowOf(id);

      await scan();

      expect(await rowOf(id), before);
      await speak(1);
      final result = await notifier().stopRecording();
      expect(await measuredDurationSeconds(result!.filePath), closeTo(3, 0.1));
    });

    test('leaves going on from a finished recording going, and the stop joins '
        'the new part after the first', () async {
      final head = await keepFinished('recording_s1.m4a', const []);
      await tone(head);
      await goOnFor(2);
      final before = await row();

      await scan();

      expect(await row(), before);
      final result = await notifier().stopRecording();
      expect(await measuredDurationSeconds(result!.filePath), closeTo(4, 0.2));
      expect(await loudness(result.filePath, '-t 1.8'), greaterThan(-30));
      expect(await loudness(result.filePath, '-ss 2.4'), lessThan(-60));
    });

    test('leaves a recording stopped in this run alone while its save form '
        'is open', () async {
      final id = await startNew();
      await speak(2);
      await notifier().stopRecording();
      final before = await rowOf(id);

      await scan();

      expect(await rowOf(id), before);
      expect(container.read(interruptedSessionsProvider), isEmpty);
    });

    test('still repairs a recording left by an earlier run and offers it in '
        '«Para salvar», and leaves the new one alone', () async {
      await leftActiveByEarlierRun('old');
      final id = await startNew();
      await speak(1);
      final before = await rowOf(id);

      await scan();

      final offered = container.read(interruptedSessionsProvider).single;
      expect(offered.sessionId, 'old');
      expect(offered.segmentCount, 1);
      expect(await rowOf(id), before);
      expect(
        container.read(recordingSessionNotifierProvider).isRecording,
        true,
      );
    });

    final launchesGoneWrong = <String, Future<void> Function()>{
      'a scan that throws': () async {
        await leftActiveByEarlierRun('old');
        disk.fails = true;
        await expectLater(scan(), throwsStateError);
      },
      'a trash tidy that returns early': () async {
        File('${docs.path}/.trash').writeAsStringSync('not a folder');
        await RecordingTrash.tidyAtLaunch(
          container.read(recordingSessionRepositoryProvider),
          thenScan: scan,
          reporter: reported,
        );
      },
    };
    for (final MapEntry(key: launch, value: goWrong)
        in launchesGoneWrong.entries) {
      test('after $launch, a recording still starts and is saved', () async {
        await goWrong();

        await startNew();
        await speak(2);
        final result = await notifier().stopRecording();

        expect(
          await measuredDurationSeconds(result!.filePath),
          closeTo(2, 0.1),
        );
      });
    }
  });

  Future<String> stopWithTheDiskFull() async {
    container.dispose();
    container = start(diskFull: true);
    await notifier().startRecording('gen_narrative', '', projectId: 'p1');
    final id = container.read(recordingSessionNotifierProvider).sessionId!;
    for (var i = 0; i < 121; i++) {
      pcm.add(Uint8List(32000));
      await pumpEventQueue();
    }
    expect(await notifier().stopRecording(), isNull);
    await container.read(recoveryCoordinatorProvider).refresh();
    return id;
  }

  test(
    'a piece whose append failed, with the disk still full at the stop, '
    'is in the recording once and still on the disk once it is loaded',
    () async {
      final id = await stopWithTheDiskFull();

      await notifier().loadInterruptedSession(id);

      final pieces = [
        for (var i = 0; i < 3; i++) SegmentPaths.forSegment(docs.path, id, i),
      ];
      final session = await container
          .read(recordingSessionRepositoryProvider)
          .getById(id);
      expect(
        container
            .read(recordingSessionRepositoryProvider)
            .decodeSegmentPaths(session!),
        pieces,
      );
      for (final piece in pieces) {
        expect(File(piece).existsSync(), isTrue, reason: piece);
      }
    },
  );

  test('«Salvar» on a recording whose append failed, once the disk is free, '
      'keeps every piece of it', () async {
    final id = await stopWithTheDiskFull();
    container.dispose();
    container = start();

    final result = await container
        .read(interruptedSessionsNotifierProvider.notifier)
        .save(id);

    expect(await measuredDurationSeconds(result!.filePath), closeTo(121, 0.2));
  });

  group('going on from a finished recording, a write fails', () {
    String piece(int index) => SegmentPaths.forSegment(docs.path, 's1', index);

    Future<void> savedUpTo(Duration audio) async {
      final reached = Completer<void>();
      final listening = container.listen(
        recordingSessionNotifierProvider.select((s) => s.lastCheckpointAt),
        (_, saved) {
          if (saved != null && saved >= audio && !reached.isCompleted) {
            reached.complete();
          }
        },
        fireImmediately: true,
      );
      await reached.future;
      listening.close();
    }

    Future<String> dieWhileGoingOnWithAFailedWrite() async {
      final head = await keepFinished('recording_s1.m4a', const []);
      await tone(head);
      container.dispose();
      container = start(diskFull: true, failingAppend: 1);
      await goOnFor(121);
      await savedUpTo(const Duration(seconds: 120));
      addTearDown(container.dispose);
      container = start();
      await container.read(recoveryCoordinatorProvider).scanOnStartup();
      return head;
    }

    test(
      'a piece whose write failed, then one that was written, then a '
      'restart: «Continuar» has every piece, in order, and deletes none',
      () async {
        final head = await dieWhileGoingOnWithAFailedWrite();

        await notifier().loadInterruptedSession('s1');

        final repo = container.read(recordingSessionRepositoryProvider);
        final pieces = [piece(1), piece(2), piece(3)];
        expect(repo.decodeSegmentPaths((await row())!), [head, ...pieces]);
        for (final kept in pieces) {
          expect(File(kept).lengthSync(), greaterThan(44), reason: kept);
        }
      },
    );

    test('a joined piece whose deletion failed is not attached again after a '
        'restart', () async {
      final head = await dieWhileGoingOnWithAFailedWrite();
      final stuck = piece(1);
      container.dispose();
      container = start(undeletable: {stuck});
      final result = await container
          .read(interruptedSessionsNotifierProvider.notifier)
          .save('s1');
      expect(File(stuck).existsSync(), isTrue);

      final next = start();
      addTearDown(next.dispose);
      await next.read(recoveryCoordinatorProvider).scanOnStartup();

      final session = await next
          .read(recordingSessionRepositoryProvider)
          .getById('s1');
      expect(session!.finalizedAudioPath, result!.filePath);
      expect(jsonDecode(session.segmentPathsJson), isEmpty);
      expect(File(head).existsSync(), isFalse);
      expect(
        next.read(interruptedSessionsProvider).single.totalDuration,
        Duration(milliseconds: (result.durationSeconds * 1000).round()),
      );
    });

    test('a stop that fails after a piece whose write failed, then «Salvar»: '
        'the recording holds every piece', () async {
      final head = await keepFinished('recording_s1.m4a', const []);
      await tone(head);
      container.dispose();
      container = start(diskFull: true);
      await goOnFor(121);
      expect(await notifier().stopRecording(), isNull);
      container.dispose();
      container = start();

      final result = await container
          .read(interruptedSessionsNotifierProvider.notifier)
          .save('s1');

      expect(
        await measuredDurationSeconds(result!.filePath),
        closeTo(123, 0.3),
      );
    });

    test('a last piece whose write failed, joined at the stop and not '
        'deleted, is not attached again after a restart', () async {
      final head = await keepFinished('recording_s1.m4a', const []);
      await tone(head);
      container.dispose();
      container = start(
        diskFull: true,
        realJoin: true,
        failingAppend: 3,
        undeletable: {piece(3)},
      );
      await goOnFor(121);
      final result = await notifier().stopRecording();
      expect(File(piece(3)).existsSync(), isTrue);

      final next = start();
      addTearDown(next.dispose);
      await next.read(recoveryCoordinatorProvider).scanOnStartup();

      final session = await next
          .read(recordingSessionRepositoryProvider)
          .getById('s1');
      expect(session!.finalizedAudioPath, result!.filePath);
      expect(
        next
            .read(recordingSessionRepositoryProvider)
            .decodeSegmentPaths(session),
        isNot(contains(piece(3))),
      );
    });
  });

  group('«Salvar» on a kept recording whose join does not fit', () {
    late String head;
    late Map<String, List<int>> before;

    Map<String, List<int>> files() => {
      for (final f in docs.listSync().whereType<File>())
        f.path: f.readAsBytesSync(),
    };

    setUp(() async {
      head = await keepFinished('recording_s1.m4a', const []);
      await tone(head);
      await goOnFor(2);
      addTearDown(container.dispose);
      container = start();
      await container.read(recoveryCoordinatorProvider).scanOnStartup();
      before = files();
    });

    Future<Object?> saveOn(ProviderContainer phone) async {
      container.dispose();
      container = phone;
      try {
        await container
            .read(interruptedSessionsNotifierProvider.notifier)
            .save('s1');
      } on SaveFailed catch (failed) {
        return failed.noSpace;
      }
      return null;
    }

    int room(int wavQuarters) => [
      for (final MapEntry(key: path, value: bytes) in before.entries)
        path.endsWith('.wav') ? bytes.length * wavQuarters ~/ 4 : bytes.length,
    ].fold(0, (sum, size) => sum + size);

    final failures = {
      'with too little space, says there is no space': (
        () => start(diskFull: true, freeBytes: 1000),
        true,
      ),
      'with room for the recording but not for its compressed copy, says '
          'there is no space': (
        () => start(diskFull: true, freeBytes: room(5)),
        true,
      ),
      'with room for the recording and its compressed copy, says it could '
          'not save': (
        () => start(diskFull: true, freeBytes: room(7)),
        false,
      ),
      'where the free space reads as none, says there is no space': (
        () => start(diskFull: true, freeBytes: 0),
        true,
      ),
      'with space to spare, says it could not save': (
        () => start(diskFull: true),
        false,
      ),
      'that cannot keep the join, with too little space, says there is no '
          'space': (
        () => start(keepFails: true, freeBytes: 1000),
        true,
      ),
    };
    for (final MapEntry(key: name, value: (phone, noSpace))
        in failures.entries) {
      test('$name and keeps every file', () async {
        expect(await saveOn(phone()), noSpace);

        await container.read(recoveryCoordinatorProvider).refresh();
        expect(
          container.read(interruptedSessionsProvider).single.sessionId,
          's1',
        );
        expect(files(), before);
      });
    }

    test(
      'after no space, with space again, saves the whole recording',
      () async {
        expect(await saveOn(start(diskFull: true, freeBytes: 1000)), isTrue);

        container.dispose();
        container = start();
        final result = await container
            .read(interruptedSessionsNotifierProvider.notifier)
            .save('s1');

        expect(
          await measuredDurationSeconds(result!.filePath),
          closeTo(4, 0.2),
        );
      },
    );
  });

  test('«Salvar» that cannot keep the join of a recording with nothing new '
      'keeps the finished file and says there is no space', () async {
    final head = await keepFinished('recording_s1.m4a', const []);
    await tone(head);
    final audio = File(head).readAsBytesSync();
    await container.read(recordingSessionRepositoryProvider).continueFrom(
      's1',
      [head],
      2,
    );
    container.dispose();
    container = start(keepFails: true, freeBytes: 1);

    await expectLater(
      container.read(interruptedSessionsNotifierProvider.notifier).save('s1'),
      throwsA(isA<SaveFailed>().having((f) => f.noSpace, 'noSpace', isTrue)),
    );

    expect(File(head).readAsBytesSync(), audio);
  });
}
