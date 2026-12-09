import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/recording/data/services/recording_concat_service.dart';
import 'package:oral_collector/features/recording/data/services/recording_finalization_service.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';

const _sampleRate = 16000;
const _numChannels = 1;
const _bitsPerSample = 16;

Uint8List _buildWavFile(List<int> samples, {int sampleRate = _sampleRate}) {
  final byteRate = sampleRate * _numChannels * _bitsPerSample ~/ 8;
  final blockAlign = _numChannels * _bitsPerSample ~/ 8;
  final dataSize = samples.length * 2;
  final fileSize = 36 + dataSize;

  final builder = BytesBuilder();
  builder.add('RIFF'.codeUnits);
  builder.add(_uint32LE(fileSize));
  builder.add('WAVE'.codeUnits);
  builder.add('fmt '.codeUnits);
  builder.add(_uint32LE(16));
  builder.add(_uint16LE(1));
  builder.add(_uint16LE(_numChannels));
  builder.add(_uint32LE(sampleRate));
  builder.add(_uint32LE(byteRate));
  builder.add(_uint16LE(blockAlign));
  builder.add(_uint16LE(_bitsPerSample));
  builder.add('data'.codeUnits);
  builder.add(_uint32LE(dataSize));
  for (final s in samples) {
    builder.add(_int16LE(s));
  }
  return builder.toBytes();
}

List<int> _uint32LE(int v) => [
  v & 0xff,
  (v >> 8) & 0xff,
  (v >> 16) & 0xff,
  (v >> 24) & 0xff,
];
List<int> _uint16LE(int v) => [v & 0xff, (v >> 8) & 0xff];
List<int> _int16LE(int v) => [v & 0xff, (v >> 8) & 0xff];

class _StubConcatService implements RecordingConcatService {
  _StubConcatService({this.result, this.error});

  final String? Function()? result;
  final Object? error;
  int callCount = 0;

  @override
  Future<String?> concatSegments({
    required List<String> segmentPaths,
    required String outputPath,
  }) async {
    callCount++;
    if (error != null) throw error!;
    final path = result?.call();
    if (path != null) {
      // Simulate ffmpeg writing the output file so downstream reads succeed.
      await File(path).writeAsBytes(Uint8List(8));
    }
    return path;
  }
}

class _CapturingReporter implements ErrorReporter {
  final List<Object> errors = [];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) {
    errors.add(error);
  }

  @override
  void addBreadcrumb(
    String message, {
    String? category,
    ErrorLevel level = ErrorLevel.info,
    Map<String, Object?>? data,
  }) {}

  @override
  void setUser({
    String? id,
    String? username,
    String? email,
    Map<String, Object?>? data,
  }) {}

  @override
  void clearUser() {}

  @override
  void setTag(String key, String value) {}
}

void main() {
  late Directory tmp;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('finalization_test_');
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  Future<Directory> tmpDocsDir() async => tmp;

  Future<bool> okCompress(String src, String dst) async {
    await File(dst).writeAsBytes(Uint8List(16));
    return true;
  }

  Future<bool> failingCompress(String src, String dst) async => false;

  group('finalize - empty segments', () {
    test('returns null on empty segmentPaths and emits no stages', () async {
      final service = RecordingFinalizationService(
        concat: _StubConcatService(),
        documentsDirFn: tmpDocsDir,
        compressFn: okCompress,
      );
      final stages = <FinalizationStage>[];

      final outcome = await service.finalize(
        sessionId: 's',
        segmentPaths: const [],
        totalDuration: const Duration(seconds: 1),
        onStage: stages.add,
      );

      expect(outcome, isNull);
      expect(stages, isEmpty);
    });
  });

  group('finalize - single segment paths', () {
    test('single m4a segment skips combining and compressing stages', () async {
      final m4a = '${tmp.path}/seg.m4a';
      await File(m4a).writeAsBytes(Uint8List(8));

      final service = RecordingFinalizationService(
        concat: _StubConcatService(),
        documentsDirFn: tmpDocsDir,
        compressFn: okCompress,
      );
      final stages = <FinalizationStage>[];

      final outcome = await service.finalize(
        sessionId: 'sess',
        segmentPaths: [m4a],
        totalDuration: const Duration(seconds: 5),
        onStage: stages.add,
      );

      expect(stages, [FinalizationStage.finalizing]);
      expect(outcome, isNotNull);
      expect(outcome!.result.filePath, m4a);
      expect(outcome.result.format, 'm4a');
      expect(outcome.degraded, isFalse);
    });

    test(
      'single wav segment emits finalizing then compressing and produces m4a',
      () async {
        final wav = '${tmp.path}/seg.wav';
        await File(wav).writeAsBytes(_buildWavFile([1, 2, 3]));

        final service = RecordingFinalizationService(
          concat: _StubConcatService(),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        );
        final stages = <FinalizationStage>[];

        final outcome = await service.finalize(
          sessionId: 'sess',
          segmentPaths: [wav],
          totalDuration: const Duration(seconds: 5),
          onStage: stages.add,
        );

        expect(stages, [
          FinalizationStage.finalizing,
          FinalizationStage.compressingAudio,
        ]);
        expect(outcome, isNotNull);
        expect(outcome!.result.filePath, endsWith('recording_sess.m4a'));
        expect(outcome.result.format, 'm4a');
        expect(outcome.degraded, isFalse);
      },
    );
  });

  group('finalize - multi-segment WAV (happy path)', () {
    test(
      'emits finalizing → combiningSegments → compressingAudio for multi-wav '
      'when ffmpeg concat succeeds and compress succeeds',
      () async {
        final w1 = '${tmp.path}/s1.wav';
        final w2 = '${tmp.path}/s2.wav';
        await File(w1).writeAsBytes(_buildWavFile([1, 2]));
        await File(w2).writeAsBytes(_buildWavFile([3, 4]));

        final concatOut = '${tmp.path}/concat_sess.wav';
        final service = RecordingFinalizationService(
          concat: _StubConcatService(result: () => concatOut),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        );
        final stages = <FinalizationStage>[];

        final outcome = await service.finalize(
          sessionId: 'sess',
          segmentPaths: [w1, w2],
          totalDuration: const Duration(seconds: 5),
          onStage: stages.add,
        );

        expect(stages, [
          FinalizationStage.finalizing,
          FinalizationStage.combiningSegments,
          FinalizationStage.compressingAudio,
        ]);
        expect(outcome, isNotNull);
        expect(outcome!.result.filePath, endsWith('recording_sess.m4a'));
        expect(outcome.degraded, isFalse);
      },
    );
  });

  group('finalize - deleteSources flag (crash recovery)', () {
    test(
      'deleteSources=false keeps the original segment files after a successful '
      'concat + compress (so a cancelled recovery can still re-recover)',
      () async {
        final w1 = '${tmp.path}/s1.wav';
        final w2 = '${tmp.path}/s2.wav';
        await File(w1).writeAsBytes(_buildWavFile([1, 2]));
        await File(w2).writeAsBytes(_buildWavFile([3, 4]));

        final concatOut = '${tmp.path}/concat_sess.wav';
        final service = RecordingFinalizationService(
          concat: _StubConcatService(result: () => concatOut),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        );

        final outcome = await service.finalize(
          sessionId: 'sess',
          segmentPaths: [w1, w2],
          totalDuration: const Duration(seconds: 5),
          deleteSources: false,
        );

        // Give any (incorrect) unawaited deletion a chance to run before we
        // assert the sources survived.
        await Future<void>.delayed(const Duration(milliseconds: 100));

        expect(outcome, isNotNull);
        expect(File(w1).existsSync(), isTrue);
        expect(File(w2).existsSync(), isTrue);
      },
    );

    test('deleteSources=false keeps the single WAV segment after a successful '
        'compress (single-segment recovery can still re-derive)', () async {
      final wav = '${tmp.path}/seg.wav';
      await File(wav).writeAsBytes(_buildWavFile([1, 2, 3]));

      final service = RecordingFinalizationService(
        concat: _StubConcatService(),
        documentsDirFn: tmpDocsDir,
        compressFn: okCompress,
      );

      final outcome = await service.finalize(
        sessionId: 'sess',
        segmentPaths: [wav],
        totalDuration: const Duration(seconds: 5),
        deleteSources: false,
      );

      // Give any (incorrect) unawaited deletion a chance to run before we
      // assert the source survived.
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(outcome, isNotNull);
      expect(File(wav).existsSync(), isTrue);
    });

    test('deleteSources=false reclaims the derived pure-Dart concat temp while '
        'keeping the original segments', () async {
      final w1 = '${tmp.path}/s1.wav';
      final w2 = '${tmp.path}/s2.wav';
      await File(w1).writeAsBytes(_buildWavFile([1, 2]));
      await File(w2).writeAsBytes(_buildWavFile([3, 4]));

      // ffmpeg concat "fails" (returns null) so the pure-Dart fallback runs;
      // its output is a derived temp the service owns, not an original.
      final service = RecordingFinalizationService(
        concat: _StubConcatService(result: () => null),
        documentsDirFn: tmpDocsDir,
        compressFn: okCompress,
      );

      final outcome = await service.finalize(
        sessionId: 'sess',
        segmentPaths: [w1, w2],
        totalDuration: const Duration(seconds: 5),
        deleteSources: false,
      );

      // Give the fire-and-forget temp reclaim a chance to run.
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(outcome, isNotNull);
      expect(outcome!.degraded, isTrue);
      // Originals survive (deleteSources:false)...
      expect(File(w1).existsSync(), isTrue);
      expect(File(w2).existsSync(), isTrue);
      // ...and the derived intermediate is reclaimed: the only files left in
      // the docs dir are the two originals and the produced recording.
      final remaining = tmp
          .listSync()
          .whereType<File>()
          .map((f) => f.path)
          .toSet();
      expect(remaining, {w1, w2, outcome.result.filePath});
    });
  });

  group('finalize - concat fallbacks', () {
    test(
      'pure-Dart WAV fallback runs when ffmpeg concat returns null and marks '
      'outcome as degraded',
      () async {
        final w1 = '${tmp.path}/s1.wav';
        final w2 = '${tmp.path}/s2.wav';
        await File(w1).writeAsBytes(_buildWavFile([1, 2]));
        await File(w2).writeAsBytes(_buildWavFile([3, 4]));

        final service = RecordingFinalizationService(
          concat: _StubConcatService(result: () => null),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        );

        final outcome = await service.finalize(
          sessionId: 'sess',
          segmentPaths: [w1, w2],
          totalDuration: const Duration(seconds: 5),
        );

        expect(outcome, isNotNull);
        expect(outcome!.degraded, isTrue);
        expect(outcome.result.filePath, endsWith('recording_sess.m4a'));
      },
    );

    test(
      'ffmpeg concat throwing is treated as a concat failure (graceful)',
      () async {
        final w1 = '${tmp.path}/s1.wav';
        final w2 = '${tmp.path}/s2.wav';
        await File(w1).writeAsBytes(_buildWavFile([1, 2]));
        await File(w2).writeAsBytes(_buildWavFile([3, 4]));

        final service = RecordingFinalizationService(
          concat: _StubConcatService(error: Exception('boom')),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        );

        final outcome = await service.finalize(
          sessionId: 'sess',
          segmentPaths: [w1, w2],
          totalDuration: const Duration(seconds: 5),
        );

        expect(outcome, isNotNull);
        expect(outcome!.degraded, isTrue);
      },
    );

    test('three pieces that cannot be joined are not saved as the first one: '
        'it throws and leaves the three pieces as the only files', () async {
      final pieces = [
        for (final n in [1, 2, 3]) '${tmp.path}/rec_sess_00$n.m4a',
      ];
      for (final (i, piece) in pieces.indexed) {
        await File(piece).writeAsBytes(utf8.encode('P$i'));
      }

      await expectLater(
        RecordingFinalizationService(
          concat: _CopyConcat(copyJoinWorks: false),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        ).finalize(
          sessionId: 'sess',
          segmentPaths: pieces,
          totalDuration: const Duration(seconds: 30),
        ),
        throwsA(isA<JoinFailed>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(tmp.listSync().map((e) => e.path).toSet(), pieces.toSet());
      for (final (i, piece) in pieces.indexed) {
        expect(await File(piece).readAsString(), 'P$i');
      }
    });

    test('three WAV pieces that neither route can join throw', () async {
      final junk = '${tmp.path}/s1.wav';
      final w2 = '${tmp.path}/s2.wav';
      final w3 = '${tmp.path}/s3.wav';
      await File(junk).writeAsBytes(Uint8List(20));
      await File(w2).writeAsBytes(_buildWavFile([1, 2]));
      await File(w3).writeAsBytes(_buildWavFile([5, 6]));

      await expectLater(
        RecordingFinalizationService(
          concat: _StubConcatService(result: () => null),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        ).finalize(
          sessionId: 'sess',
          segmentPaths: [junk, w2, w3],
          totalDuration: const Duration(seconds: 5),
        ),
        throwsA(isA<JoinFailed>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(tmp.listSync().map((e) => e.path).toSet(), {junk, w2, w3});
    });

    test('when the fallback meets a piece at another sample rate it saves '
        'nothing and keeps every piece', () async {
      final w1 = '${tmp.path}/s1.wav';
      final w2 = '${tmp.path}/s2.wav';
      final w3 = '${tmp.path}/s3.wav';
      await File(w1).writeAsBytes(_buildWavFile([1, 2]));
      await File(w2).writeAsBytes(_buildWavFile([3, 4], sampleRate: 44100));
      await File(w3).writeAsBytes(_buildWavFile([5, 6]));

      await expectLater(
        RecordingFinalizationService(
          concat: _StubConcatService(result: () => null),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
        ).finalize(
          sessionId: 'sess',
          segmentPaths: [w1, w2, w3],
          totalDuration: const Duration(seconds: 5),
        ),
        throwsA(isA<JoinFailed>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(tmp.listSync().map((e) => e.path).toSet(), {w1, w2, w3});
    });

    test('the kept pieces, joined later when the join works, give one '
        'recording holding the three in order', () async {
      final pieces = [
        for (final n in [1, 2, 3]) '${tmp.path}/rec_sess_00$n.m4a',
      ];
      for (final (i, piece) in pieces.indexed) {
        await File(piece).writeAsBytes(utf8.encode('P$i'));
      }
      RecordingFinalizationService service(bool works) =>
          RecordingFinalizationService(
            concat: _CopyConcat(copyJoinWorks: works),
            documentsDirFn: tmpDocsDir,
            compressFn: okCompress,
          );
      Future<FinalizationOutcome?> finalize(bool works) =>
          service(works).finalize(
            sessionId: 'sess',
            segmentPaths: pieces,
            totalDuration: const Duration(seconds: 30),
          );

      await expectLater(finalize(false), throwsA(isA<JoinFailed>()));
      final outcome = await finalize(true);

      expect(await File(outcome!.result.filePath).readAsString(), 'P0P1P2');
      expect(outcome.result.durationSeconds, 30);
    });
  });

  group('finalize - compress fallbacks', () {
    test('compress failure on WAV returns format=wav RecordingResult and '
        'marks outcome as degraded', () async {
      final wav = '${tmp.path}/seg.wav';
      await File(wav).writeAsBytes(_buildWavFile([1, 2, 3]));

      final service = RecordingFinalizationService(
        concat: _StubConcatService(),
        documentsDirFn: tmpDocsDir,
        compressFn: failingCompress,
      );

      final outcome = await service.finalize(
        sessionId: 'sess',
        segmentPaths: [wav],
        totalDuration: const Duration(seconds: 5),
      );

      expect(outcome, isNotNull);
      expect(outcome!.degraded, isTrue);
      expect(outcome.result.filePath, wav);
      expect(outcome.result.format, 'wav');
    });

    test('compress throwing is treated as a compress failure', () async {
      final wav = '${tmp.path}/seg.wav';
      await File(wav).writeAsBytes(_buildWavFile([1, 2, 3]));

      final service = RecordingFinalizationService(
        concat: _StubConcatService(),
        documentsDirFn: tmpDocsDir,
        compressFn: (_, _) async => throw Exception('compress boom'),
      );

      final outcome = await service.finalize(
        sessionId: 'sess',
        segmentPaths: [wav],
        totalDuration: const Duration(seconds: 5),
      );

      expect(outcome, isNotNull);
      expect(outcome!.degraded, isTrue);
      expect(outcome.result.format, 'wav');
    });
  });

  group('finalize - callback semantics', () {
    test('works without onStage callback (optional parameter)', () async {
      final wav = '${tmp.path}/seg.wav';
      await File(wav).writeAsBytes(_buildWavFile([1]));

      final service = RecordingFinalizationService(
        concat: _StubConcatService(),
        documentsDirFn: tmpDocsDir,
        compressFn: okCompress,
      );

      final outcome = await service.finalize(
        sessionId: 'sess',
        segmentPaths: [wav],
        totalDuration: const Duration(seconds: 1),
      );

      expect(outcome, isNotNull);
    });

    test('totalDuration is propagated into the RecordingResult', () async {
      final m4a = '${tmp.path}/seg.m4a';
      await File(m4a).writeAsBytes(Uint8List(8));

      final service = RecordingFinalizationService(
        concat: _StubConcatService(),
        documentsDirFn: tmpDocsDir,
        compressFn: okCompress,
      );

      final outcome = await service.finalize(
        sessionId: 'sess',
        segmentPaths: [m4a],
        totalDuration: const Duration(milliseconds: 12500),
      );

      expect(outcome!.result.durationSeconds, 12.5);
    });
  });

  group('finalize - delete observability', () {
    test(
      'a failed best-effort source deletion is reported, not swallowed',
      () async {
        final w1 = '${tmp.path}/s1.wav';
        final w2 = '${tmp.path}/s2.wav';
        await File(w1).writeAsBytes(_buildWavFile([1, 2]));
        await File(w2).writeAsBytes(_buildWavFile([3, 4]));

        final concatOut = '${tmp.path}/concat_sess.wav';
        final reporter = _CapturingReporter();

        final service = RecordingFinalizationService(
          concat: _StubConcatService(result: () => concatOut),
          documentsDirFn: tmpDocsDir,
          compressFn: okCompress,
          deleteFn: (_) async =>
              throw const FileSystemException('delete failed'),
          reporter: reporter,
        );

        await service.finalize(
          sessionId: 'sess',
          segmentPaths: [w1, w2],
          totalDuration: const Duration(seconds: 5),
          deleteSources: true,
        );

        // Deletions are fire-and-forget; let them run before asserting.
        await Future<void>.delayed(const Duration(milliseconds: 100));

        expect(reporter.errors, isNotEmpty);
      },
    );

    test('a successful deletion reports nothing', () async {
      final w1 = '${tmp.path}/s1.wav';
      final w2 = '${tmp.path}/s2.wav';
      await File(w1).writeAsBytes(_buildWavFile([1, 2]));
      await File(w2).writeAsBytes(_buildWavFile([3, 4]));

      final concatOut = '${tmp.path}/concat_sess.wav';
      final reporter = _CapturingReporter();

      final service = RecordingFinalizationService(
        concat: _StubConcatService(result: () => concatOut),
        documentsDirFn: tmpDocsDir,
        compressFn: okCompress,
        deleteFn: (_) async {},
        reporter: reporter,
      );

      await service.finalize(
        sessionId: 'sess',
        segmentPaths: [w1, w2],
        totalDuration: const Duration(seconds: 5),
        deleteSources: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(reporter.errors, isEmpty);
    });
  });

  group('finalize - going on from a finished recording', () {
    final aac = utf8.encode('AAC:');

    Future<bool> encodingCompress(String src, String dst) async {
      await File(dst).writeAsBytes([...aac, ...await File(src).readAsBytes()]);
      return true;
    }

    Future<String> write(String name, List<int> bytes) async {
      final path = '${tmp.path}/$name';
      await File(path).writeAsBytes(bytes);
      return path;
    }

    RecordingFinalizationService service({
      bool copyJoinWorks = true,
      CompressFn? compress,
    }) => RecordingFinalizationService(
      concat: _CopyConcat(copyJoinWorks: copyJoinWorks),
      documentsDirFn: tmpDocsDir,
      compressFn: compress ?? encodingCompress,
    );

    Set<String> filesInDocs() =>
        tmp.listSync().map((e) => e.path.split('/').last).toSet();

    test('a finished WAV is joined with what was recorded after it, its '
        'audio first, and compressed once into a new file', () async {
      final head = await write('concat_sess.wav', _buildWavFile([1, 2, 3]));
      final piece = await write('rec_sess_001.wav', _buildWavFile([4, 5]));

      final outcome = await service().finalize(
        sessionId: 'sess',
        segmentPaths: [head, piece],
        totalDuration: const Duration(seconds: 15),
        finishedHead: head,
      );

      final result = outcome!.result.filePath;
      expect(result, isNot(head));
      expect(await File(result).readAsBytes(), [
        ...aac,
        ..._buildWavFile([1, 2, 3, 4, 5]),
      ]);
      expect(await File(head).readAsBytes(), _buildWavFile([1, 2, 3]));
    });

    test('a finished M4A is joined by copy with the new pieces compressed '
        'once, its own bytes untouched, and no source deleted', () async {
      final old = utf8.encode('OLD');
      final head = await write('recording_sess.m4a', old);
      final p1 = await write('rec_sess_001.wav', _buildWavFile([4, 5]));
      final p2 = await write('rec_sess_002.wav', _buildWavFile([6]));

      final outcome = await service().finalize(
        sessionId: 'sess',
        segmentPaths: [p1, p2, head],
        totalDuration: const Duration(seconds: 15),
        finishedHead: head,
      );
      final result = outcome!.result.filePath;
      expect(result, isNot(head));
      expect(await File(result).readAsBytes(), [
        ...old,
        ...aac,
        ..._buildWavFile([4, 5, 6]),
      ]);
      expect(await File(head).readAsBytes(), old);
      expect(filesInDocs(), {
        'recording_sess.m4a',
        'rec_sess_001.wav',
        'rec_sess_002.wav',
        result.split('/').last,
      });
    });

    test('when the copy join fails it throws and leaves the finished file and '
        'the new pieces as they were', () async {
      final head = await write('recording_sess.m4a', utf8.encode('OLD'));
      final piece = await write('rec_sess_001.wav', _buildWavFile([4, 5]));
      final before = filesInDocs();

      await expectLater(
        service(copyJoinWorks: false).finalize(
          sessionId: 'sess',
          segmentPaths: [head, piece],
          totalDuration: const Duration(seconds: 15),
          finishedHead: head,
        ),
        throwsA(isA<JoinFailed>()),
      );

      expect(filesInDocs(), before);
      expect(await File(head).readAsString(), 'OLD');
      expect(await File(piece).readAsBytes(), _buildWavFile([4, 5]));
    });

    test('when the new pieces cannot be compressed it throws and leaves the '
        'finished file and the new pieces as they were', () async {
      final head = await write('recording_sess.m4a', utf8.encode('OLD'));
      final piece = await write('rec_sess_001.wav', _buildWavFile([4, 5]));
      final before = filesInDocs();

      await expectLater(
        service(compress: failingCompress).finalize(
          sessionId: 'sess',
          segmentPaths: [head, piece],
          totalDuration: const Duration(seconds: 15),
          finishedHead: head,
        ),
        throwsA(isA<JoinFailed>()),
      );

      expect(filesInDocs(), before);
      expect(await File(head).readAsString(), 'OLD');
      expect(await File(piece).readAsBytes(), _buildWavFile([4, 5]));
    });
  });
}

class _CopyConcat implements RecordingConcatService {
  _CopyConcat({required this.copyJoinWorks});

  final bool copyJoinWorks;

  @override
  Future<String?> concatSegments({
    required List<String> segmentPaths,
    required String outputPath,
  }) async {
    if (outputPath.endsWith('.wav')) return null;
    if (!copyJoinWorks) {
      await File(outputPath).writeAsBytes(utf8.encode('partial'));
      return null;
    }
    final bytes = [
      for (final p in segmentPaths) ...await File(p).readAsBytes(),
    ];
    await File(outputPath).writeAsBytes(bytes);
    return outputPath;
  }
}
