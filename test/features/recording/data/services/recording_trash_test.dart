import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_trash.dart';
import 'package:oral_collector/features/recording/data/services/segment_paths.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late AppDatabase db;
  late RecordingSessionRepository sessions;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('recording_trash_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sessions = RecordingSessionRepository(db);
  });

  tearDown(() async {
    await db.close();
    if (docs.existsSync()) docs.deleteSync(recursive: true);
  });

  Future<List<String>> seedSession({
    String? anchor,
    String? dir,
    String id = 's1',
  }) async {
    final paths = [
      for (var i = 0; i < 3; i++)
        SegmentPaths.forSegment(i == 2 && dir != null ? dir : docs.path, id, i),
    ];
    for (var i = 0; i < paths.length; i++) {
      File(paths[i])
        ..writeAsBytesSync([i, i + 10, i + 20])
        ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 3)));
    }
    await sessions.insertSession(
      RecordingSessionsCompanion.insert(
        id: id,
        projectId: 'proj-1',
        genreId: 'genre-1',
        startedAt: DateTime(2026, 11, 30),
        status: const Value('active'),
        segmentPathsJson: Value(jsonEncode(paths)),
      ),
    );
    if (anchor == null) return paths;
    File(anchor).writeAsBytesSync([9, 9, 9]);
    await sessions.completeWithFinalizedAudio(
      id,
      filePath: anchor,
      durationSeconds: 3,
    );
    return [...paths, anchor];
  }

  List<File> trashed() {
    final dir = Directory('${docs.path}/.trash');
    if (!dir.existsSync()) return const [];
    return dir.listSync().whereType<File>().toList();
  }

  List<File> trashedAudio() =>
      trashed().where((f) => f.path.endsWith('.wav')).toList();

  Iterable<String> present(List<String> paths) =>
      paths.where((p) => File(p).existsSync());

  Future<String?> status() async => (await sessions.getById('s1'))?.status;

  test(
    'audio recorded days ago and trashed now survives the next prune',
    () async {
      final audio = File('${docs.path}/story.m4a')..writeAsBytesSync([1, 2, 3]);
      audio.setLastModifiedSync(
        DateTime.now().subtract(const Duration(days: 3)),
      );

      await RecordingTrash.putInTrash(
        sourcePath: audio.path,
        metadata: {'id': 'rec-1'},
      );
      await RecordingTrash.pruneOldTrash();

      final trashedAudio = Directory('${docs.path}/.trash')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('_story.m4a'));
      expect(trashedAudio, hasLength(1));
    },
  );

  test('a recording of three segments goes whole to the trash', () async {
    final paths = await seedSession();

    await RecordingTrash.putRecordingInTrash(sessions, 's1');

    expect(present(paths), isEmpty);
    expect(
      trashedAudio().map((f) => f.path),
      unorderedMatches([for (final path in paths) endsWith(p.basename(path))]),
    );
    expect(await status(), 'discarded');
  });

  test('given back, every file is at its old path, byte for byte', () async {
    final paths = await seedSession();
    final bytes = [for (final p in paths) File(p).readAsBytesSync()];
    await RecordingTrash.putRecordingInTrash(sessions, 's1');
    await RecordingTrash.pruneOldTrash();

    final found = await RecordingTrash.giveBackRecording(sessions, 's1');

    expect(found, isTrue);
    expect([for (final p in paths) File(p).readAsBytesSync()], bytes);
    expect(trashed(), isEmpty);
  });

  test('a recording discarded twice at once is given back whole', () async {
    final paths = await seedSession(anchor: '${docs.path}/final_s1.m4a');
    final bytes = [for (final p in paths) File(p).readAsBytesSync()];

    await Future.wait([
      RecordingTrash.putRecordingInTrash(sessions, 's1'),
      RecordingTrash.putRecordingInTrash(sessions, 's1'),
    ]);
    final found = await RecordingTrash.giveBackRecording(sessions, 's1');

    expect(found, isTrue);
    expect([for (final p in paths) File(p).readAsBytesSync()], bytes);
    expect([await status(), trashed()], ['completed', isEmpty]);
  });

  test('a second discard arriving after the audio moved still lets the '
      'first be given back whole', () async {
    final held = _HeldDiscard(db);
    final paths = await seedSession(anchor: '${docs.path}/final_s1.m4a');
    final bytes = [for (final p in paths) File(p).readAsBytesSync()];

    final first = RecordingTrash.putRecordingInTrash(held, 's1');
    await held.reached.future;
    final second = RecordingTrash.putRecordingInTrash(held, 's1');
    held.release.complete();
    await Future.wait([first, second]);
    final found = await RecordingTrash.giveBackRecording(sessions, 's1');

    expect(found, isTrue);
    expect([for (final p in paths) File(p).readAsBytesSync()], bytes);
  });

  for (final before in ['active', 'crashed', 'completed']) {
    test('given back, a session that was $before reads $before', () async {
      final paths = await seedSession(
        anchor: before == 'completed' ? '${docs.path}/final_s1.m4a' : null,
      );
      if (before == 'crashed') await sessions.markCrashed('s1');
      await RecordingTrash.putRecordingInTrash(sessions, 's1');

      await RecordingTrash.giveBackRecording(sessions, 's1');

      expect(await status(), before);
      expect(present(paths), paths);
    });
  }

  test('a recording trashed 25 h ago cannot be given back', () async {
    final paths = await seedSession();
    await RecordingTrash.putRecordingInTrash(sessions, 's1');
    final aged = DateTime.now().subtract(const Duration(hours: 25));
    for (final f in trashed()) {
      f.setLastModifiedSync(aged);
    }

    await RecordingTrash.pruneOldTrash();
    final found = await RecordingTrash.giveBackRecording(sessions, 's1');

    expect(found, isFalse);
    expect(trashed(), isEmpty);
    expect(present(paths), isEmpty);
    expect(await status(), 'discarded');
  });

  test('a file in the trash is kept by a prune within 24 h and erased by '
      'one after', () async {
    final old = '${docs.path}/old.m4a';
    File(old).writeAsBytesSync([1, 2, 3]);
    final trashed = File(
      (await RecordingTrash.putInTrash(sourcePath: old, metadata: const {}))!,
    );

    trashed.setLastModifiedSync(
      DateTime.now().subtract(const Duration(hours: 23)),
    );
    await RecordingTrash.pruneOldTrash();
    expect(trashed.readAsBytesSync(), [1, 2, 3]);

    trashed.setLastModifiedSync(
      DateTime.now().subtract(const Duration(hours: 25)),
    );
    await RecordingTrash.pruneOldTrash();
    expect(trashed.existsSync(), isFalse);
  });

  test('a give-back missing one file puts back none of them', () async {
    final paths = await seedSession();
    await RecordingTrash.putRecordingInTrash(sessions, 's1');
    trashedAudio().firstWhere((f) => f.path.endsWith('_001.wav')).deleteSync();

    final found = await RecordingTrash.giveBackRecording(sessions, 's1');

    expect(found, isFalse);
    expect(present(paths), isEmpty);
    expect(trashedAudio(), hasLength(2));
    expect(await status(), 'discarded');
  });

  test('a give-back never overwrites a file at the old path', () async {
    final paths = await seedSession();
    await RecordingTrash.putRecordingInTrash(sessions, 's1');
    File(paths[2]).writeAsBytesSync([7]);

    final found = await RecordingTrash.giveBackRecording(sessions, 's1');

    expect(found, isFalse);
    expect(File(paths[2]).readAsBytesSync(), [7]);
    expect(present(paths), [paths[2]]);
    expect(trashedAudio(), hasLength(3));
    expect(await status(), 'discarded');
  });

  test('a file given back never overwrites a file at its old path', () async {
    final old = '${docs.path}/old.m4a';
    File(old).writeAsBytesSync([1, 2, 3]);
    final trashed = await RecordingTrash.putInTrash(
      sourcePath: old,
      metadata: const {},
    );
    File(old).writeAsBytesSync([7]);

    final given = await RecordingTrash.giveBackFile(trashed!, to: old);

    expect(given, isFalse);
    expect(File(old).readAsBytesSync(), [7]);
    expect(File(trashed).readAsBytesSync(), [1, 2, 3]);
  });

  test('a give-back that cannot move one file back puts back none', () async {
    final locked = Directory('${docs.path}/locked')..createSync();
    final paths = await seedSession(dir: locked.path);
    await RecordingTrash.putRecordingInTrash(sessions, 's1');
    Process.runSync('chmod', ['555', locked.path]);
    addTearDown(() => Process.runSync('chmod', ['755', locked.path]));

    final found = await RecordingTrash.giveBackRecording(sessions, 's1');

    expect(found, isFalse);
    expect(present(paths), isEmpty);
    expect(trashedAudio(), hasLength(3));
    expect(await status(), 'discarded');
  });

  test('a discard that cannot move one file moves none of them', () async {
    final locked = Directory('${docs.path}/locked')..createSync();
    final paths = await seedSession(dir: locked.path);
    Process.runSync('chmod', ['555', locked.path]);
    addTearDown(() => Process.runSync('chmod', ['755', locked.path]));

    await expectLater(
      RecordingTrash.putRecordingInTrash(sessions, 's1'),
      throwsA(isA<FileSystemException>()),
    );

    expect(present(paths), paths);
    expect(trashed(), isEmpty);
    expect(await status(), 'active');
  });

  Future<void> restart() => RecordingTrash.tidyAtLaunch(
    sessions,
    thenScan: () async {},
    reporter: const NoopErrorReporter(),
  );

  test(
    'a launch that cannot read the trash reports it, prunes nothing and skips the scan',
    () async {
      final paths = await seedSession();
      await RecordingTrash.putRecordingInTrash(sessions, 's1');
      for (final f in trashed()) {
        f.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 2)));
      }
      final trash = '${docs.path}/.trash';
      Process.runSync('chmod', ['000', trash]);
      final reporter = _Reported();
      var scanned = false;

      await RecordingTrash.tidyAtLaunch(
        sessions,
        thenScan: () async => scanned = true,
        reporter: reporter,
      );
      Process.runSync('chmod', ['755', trash]);

      expect(reporter.errors.single, isA<FileSystemException>());
      expect(scanned, isFalse);
      expect(present(paths), isEmpty);
      expect(trashedAudio(), hasLength(3));
    },
  );

  test('a launch that reconciles the trash then scans', () async {
    var scanned = false;

    await RecordingTrash.tidyAtLaunch(
      sessions,
      thenScan: () async => scanned = true,
      reporter: const NoopErrorReporter(),
    );

    expect(scanned, isTrue);
  });

  for (final daysOff in [0, 2]) {
    test(
      'a discard killed after the first move is undone at a launch $daysOff days later',
      () async {
        final paths = await seedSession();
        final bytes = [for (final p in paths) File(p).readAsBytesSync()];
        await RecordingTrash.putRecordingInTrash(sessions, 's1');
        for (final path in paths.skip(1)) {
          final name = p.basename(path);
          trashedAudio()
              .firstWhere((f) => f.path.endsWith(name))
              .renameSync(path);
        }
        await sessions.restoreStatus('s1', 'active');
        final off = DateTime.now().subtract(Duration(days: daysOff, hours: 1));
        for (final f in trashed()) {
          f.setLastModifiedSync(off);
        }

        await restart();

        expect([for (final p in paths) File(p).readAsBytesSync()], bytes);
        expect(trashed(), isEmpty);
        expect(await status(), 'active');
      },
    );
  }

  test('a discard whose row cannot be written is undone at launch', () async {
    final paths = await seedSession();
    final failing = _RowWriteFails(db);

    await expectLater(
      RecordingTrash.putRecordingInTrash(failing, 's1'),
      throwsStateError,
    );
    expect(present(paths), isEmpty);
    await restart();

    expect(present(paths), paths);
    expect(trashed(), isEmpty);
    expect(await status(), 'active');
  });

  test('a launch keeps a finished discard in the trash', () async {
    final paths = await seedSession();
    await RecordingTrash.putRecordingInTrash(sessions, 's1');

    await restart();

    expect(present(paths), isEmpty);
    expect(trashedAudio(), hasLength(3));
    expect(await status(), 'discarded');
  });

  for (final note in [
    utf8.encode('{"sess'),
    utf8.encode('[]'),
    utf8.encode('"x"'),
    utf8.encode('{"trashedAt": 5}'),
    utf8.encode('{"status": "active", "files": []}'),
    [0x7b, 0xff, 0xfe],
  ]) {
    test(
      'a launch over the trash note ${utf8.decode(note, allowMalformed: true)} reports it, keeps its audio and tidies the rest',
      () async {
        final kept = await seedSession();
        final other = await seedSession(id: 's2');
        for (final id in ['s1', 's2']) {
          await RecordingTrash.putRecordingInTrash(sessions, id);
          await sessions.restoreStatus(id, 'active');
        }
        final bad = trashed().firstWhere(
          (f) => f.path.endsWith('_s1.session.json'),
        )..writeAsBytesSync(note);
        for (final f in trashed()) {
          f.setLastModifiedSync(
            DateTime.now().subtract(const Duration(days: 2)),
          );
        }
        final reporter = _Reported();
        var scanned = false;

        await RecordingTrash.tidyAtLaunch(
          sessions,
          thenScan: () async => scanned = true,
          reporter: reporter,
        );
        final found = await RecordingTrash.giveBackRecording(sessions, 's1');

        expect(
          reporter.errors.single.toString(),
          contains(p.basename(bad.path)),
        );
        expect(scanned, isTrue);
        expect(found, isFalse);
        expect(present(kept), isEmpty);
        expect(trashed(), hasLength(4));
        expect(present(other), other);
      },
    );
  }

  test(
    'on the web a recording trashed on the device is not given back',
    () async {
      final paths = await seedSession();
      await RecordingTrash.putRecordingInTrash(sessions, 's1');

      final found = await RecordingTrash.giveBackRecording(
        sessions,
        's1',
        isWeb: true,
      );

      expect(found, isFalse);
      expect(present(paths), isEmpty);
      expect(trashedAudio(), hasLength(3));
      expect(await status(), 'discarded');
    },
  );

  test('on the web the trash does nothing and gives nothing back', () async {
    final paths = await seedSession();

    await RecordingTrash.putRecordingInTrash(sessions, 's1', isWeb: true);
    final found = await RecordingTrash.giveBackRecording(
      sessions,
      's1',
      isWeb: true,
    );

    expect(found, isFalse);
    expect(present(paths), paths);
    expect(trashed(), isEmpty);
    expect(await status(), 'active');
  });
}

class _RowWriteFails extends RecordingSessionRepository {
  _RowWriteFails(super.db);

  @override
  Future<void> markDiscarded(String sessionId) =>
      throw StateError('the row cannot be written');
}

class _Reported extends NoopErrorReporter {
  final errors = <Object>[];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) => errors.add(error);
}

class _HeldDiscard extends RecordingSessionRepository {
  _HeldDiscard(super.db);

  final reached = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> markDiscarded(String sessionId) async {
    if (!reached.isCompleted) reached.complete();
    await release.future;
    return super.markDiscarded(sessionId);
  }
}
