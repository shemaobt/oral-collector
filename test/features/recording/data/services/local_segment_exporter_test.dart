/// Pins the ffmpeg command strings and child-spec rules that the trim editor's
/// local save path used to build inline (lines ~784-846 of trim_editor_screen).
/// Extracted into [exportLocalSegments] so the orchestration is unit-testable
/// without a device: the ffmpeg runner, file-length probe, clock and documents
/// directory are all injected here.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/platform/ffmpeg_ops.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/joined_audio_exporter.dart';
import 'package:oral_collector/features/recording/data/services/local_segment_exporter.dart';

import '../../../../support/system_ffmpeg.dart';

void main() {
  final fixedNow = DateTime.fromMillisecondsSinceEpoch(1700000000000);
  final ts = fixedNow.millisecondsSinceEpoch;

  group('exportLocalSegments', () {
    test('boost-only save emits a whole-file volume re-encode and no index '
        'suffix on the single child title', () async {
      final commands = <String>[];
      final specs = await exportLocalSegments(
        const ExportLocalSegmentsRequest(
          sourceFilePath: '/audio/in.m4a',
          segments: [
            SegmentExportSpec(
              startSeconds: 0.0,
              endSeconds: 12.0,
              genreOverride: 'g1',
            ),
          ],
          gainDb: 3.0,
          boostOnly: true,
          originalTitle: 'My Story',
          parentGenreId: 'genreX',
        ),
        runner: (cmd) async {
          commands.add(cmd);
          return true;
        },
        fileLength: (_) async => 4242,
        clock: () => fixedNow,
        documentsDirectoryPath: () async => '/docs',
        readFormat: _appRecording,
      );

      expect(commands, hasLength(1));
      expect(
        commands.single,
        '-y -i "/audio/in.m4a" -af "volume=3.00dB" '
        '-c:a aac -b:a 56000 "/docs/split_${ts}_0.m4a"',
      );
      expect(specs, hasLength(1));
      final s = specs.single;
      // id is `<timestamp>_<index>_<parentGenreId hash>`; pin the structure
      // without re-deriving the hash (which would just mirror the impl).
      expect(s.id, startsWith('${ts}_0_'));
      expect(s.title, 'My Story');
      expect(s.localFilePath, '/docs/split_${ts}_0.m4a');
      expect(s.durationSeconds, 12.0);
      expect(s.fileSizeBytes, 4242);
      expect(s.genreOverride, 'g1');
    });

    test('split with gain emits trim + volume re-encode per kept segment with '
        'its own overrides and the original title', () async {
      final commands = <String>[];
      final specs = await exportLocalSegments(
        const ExportLocalSegmentsRequest(
          sourceFilePath: '/audio/in.m4a',
          segments: [
            SegmentExportSpec(
              startSeconds: 0.0,
              endSeconds: 5.5,
              subcategoryOverride: 'sub1',
            ),
            SegmentExportSpec(
              startSeconds: 5.5,
              endSeconds: 10.0,
              registerOverride: 'reg1',
            ),
          ],
          gainDb: -2.0,
          boostOnly: false,
          originalTitle: 'Tale',
          parentGenreId: 'g',
        ),
        runner: (cmd) async {
          commands.add(cmd);
          return true;
        },
        fileLength: (_) async => 100,
        clock: () => fixedNow,
        documentsDirectoryPath: () async => '/docs',
        readFormat: _appRecording,
      );

      expect(commands, [
        '-y -i "/audio/in.m4a" -ss 0.0 -to 5.5 -af "volume=-2.00dB" '
            '-c:a aac -b:a 56000 "/docs/split_${ts}_0.m4a"',
        '-y -i "/audio/in.m4a" -ss 5.5 -to 10.0 -af "volume=-2.00dB" '
            '-c:a aac -b:a 56000 "/docs/split_${ts}_1.m4a"',
      ]);
      expect(specs.map((s) => s.title), ['Tale', 'Tale']);
      expect(specs[0].subcategoryOverride, 'sub1');
      expect(specs[1].registerOverride, 'reg1');
      expect(specs[0].durationSeconds, 5.5);
      expect(specs[1].durationSeconds, closeTo(4.5, 1e-9));
    });

    test(
      'every kept part keeps the title of the recording it came from',
      () async {
        final specs = await exportLocalSegments(
          const ExportLocalSegmentsRequest(
            sourceFilePath: '/audio/in.m4a',
            segments: [
              SegmentExportSpec(startSeconds: 0.0, endSeconds: 4.0),
              SegmentExportSpec(startSeconds: 4.0, endSeconds: 8.0),
              SegmentExportSpec(startSeconds: 8.0, endSeconds: 12.0),
            ],
            gainDb: 0.0,
            boostOnly: false,
            originalTitle: 'Chegada da família ao rio',
            parentGenreId: 'g',
          ),
          runner: (_) async => true,
          fileLength: (_) async => 100,
          clock: () => fixedNow,
          documentsDirectoryPath: () async => '/docs',
          readFormat: _appRecording,
        );

        expect(specs.map((s) => s.title), [
          'Chegada da família ao rio',
          'Chegada da família ao rio',
          'Chegada da família ao rio',
        ]);
      },
    );

    test('split without gain emits a stream-copy trim command', () async {
      final commands = <String>[];
      await exportLocalSegments(
        const ExportLocalSegmentsRequest(
          sourceFilePath: '/a.m4a',
          // Comfortably above the re-encode floor, so this test pins the
          // stream-copy command and not the threshold (ENG-66).
          segments: [SegmentExportSpec(startSeconds: 1.0, endSeconds: 12.0)],
          gainDb: 0.0,
          boostOnly: false,
          originalTitle: 'X',
          parentGenreId: 'g',
        ),
        runner: (cmd) async {
          commands.add(cmd);
          return true;
        },
        fileLength: (_) async => 1,
        clock: () => fixedNow,
        documentsDirectoryPath: () async => '/docs',
        readFormat: _appRecording,
      );

      expect(
        commands.single,
        '-y -i "/a.m4a" -ss 1.0 -to 12.0 -c copy "/docs/split_${ts}_0.m4a"',
      );
    });

    test('a part with a stretch taken out is one file of what is left, '
        'joined', () async {
      final commands = <String>[];
      final specs = await exportLocalSegments(
        const ExportLocalSegmentsRequest(
          sourceFilePath: '/a.m4a',
          segments: [
            SegmentExportSpec(
              startSeconds: 0.0,
              endSeconds: 90.0,
              removed: [KeptRange(startSeconds: 30.0, endSeconds: 50.0)],
            ),
          ],
          gainDb: 0.0,
          boostOnly: false,
          originalTitle: 'X',
          parentGenreId: 'g',
        ),
        runner: (cmd) async {
          commands.add(cmd);
          return true;
        },
        fileLength: (_) async => 1,
        clock: () => fixedNow,
        documentsDirectoryPath: () async => '/docs',
        readFormat: _appRecording,
      );

      expect(
        commands.single,
        '-y -i "/a.m4a" -filter_complex "'
        '[0:a]atrim=start=0.0:end=30.0,asetpts=PTS-STARTPTS[k0];'
        '[0:a]atrim=start=50.0:end=90.0,asetpts=PTS-STARTPTS[k1];'
        '[k0][k1]concat=n=2:v=0:a=1[out]" -map "[out]" '
        '-c:a aac -b:a 56000 "/docs/split_${ts}_0.m4a"',
      );
      expect(specs.single.durationSeconds, 70.0);
    });

    test(
      'ENG-66: a short segment without a gain change must be re-encoded',
      () {
        expect(
          segmentNeedsReencode(segmentSeconds: 0.5, gainDb: 0.0),
          isTrue,
          reason: 'meio segundo é curto demais para -c copy num AAC/m4a',
        );
      },
    );

    test(
      'ENG-66: a long segment without a gain change may be stream-copied',
      () {
        expect(
          segmentNeedsReencode(segmentSeconds: 30.0, gainDb: 0.0),
          isFalse,
          reason: 'sem mudança de ganho, trinta segundos podem ser copiados',
        );
      },
    );

    test(
      'ENG-66: a gain change forces a re-encode however long the segment',
      () {
        expect(segmentNeedsReencode(segmentSeconds: 30.0, gainDb: 3.0), isTrue);
      },
    );

    test('throws when the ffmpeg runner reports failure', () async {
      await expectLater(
        exportLocalSegments(
          const ExportLocalSegmentsRequest(
            sourceFilePath: '/a.m4a',
            segments: [SegmentExportSpec(startSeconds: 0, endSeconds: 1)],
            gainDb: 0.0,
            boostOnly: false,
            originalTitle: 'X',
            parentGenreId: 'g',
          ),
          runner: (_) async => false,
          fileLength: (_) async => 1,
          clock: () => fixedNow,
          documentsDirectoryPath: () async => '/docs',
          readFormat: _appRecording,
        ),
        throwsException,
      );
    });
  });

  group('the files an edit writes', () {
    late Directory dir;
    late String recording;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('local_segment_exporter_');
      final voice = '${dir.path}/voice.wav';
      recording = '${dir.path}/voice.m4a';
      await writeLoudVoice(voice, seconds: 20);
      await compressToM4a(voice, recording, runner: runSystemFFmpeg);
    });

    tearDown(() => dir.deleteSync(recursive: true));

    Future<List<SplitSegmentSpec>> export(
      String source,
      List<SegmentExportSpec> segments, {
      double gainDb = 0,
      bool boostOnly = false,
      AudioFormatReader readFormat = readSystemAudioFormat,
    }) => exportLocalSegments(
      ExportLocalSegmentsRequest(
        sourceFilePath: source,
        segments: segments,
        gainDb: gainDb,
        boostOnly: boostOnly,
        originalTitle: 'X',
        parentGenreId: 'g',
      ),
      runner: runSystemFFmpeg,
      documentsDirectoryPath: () async => dir.path,
      readFormat: readFormat,
    );

    Future<void> expectPlaysToTheEnd(SplitSegmentSpec part) async {
      expect(
        await largestFrameBytes(part.localFilePath),
        lessThanOrEqualTo(768),
      );
      expect(
        await measuredDurationSeconds(part.localFilePath),
        closeTo(part.durationSeconds, 0.064),
      );
    }

    test('a recording made louder plays to its end on an iPhone', () async {
      final parts = await export(
        recording,
        const [SegmentExportSpec(startSeconds: 0, endSeconds: 20)],
        gainDb: 6,
        boostOnly: true,
      );

      await expectPlaysToTheEnd(parts.single);
    });

    test('a recording with a stretch taken out plays to its end on an '
        'iPhone', () async {
      final parts = await export(recording, const [
        SegmentExportSpec(
          startSeconds: 0,
          endSeconds: 20,
          removed: [KeptRange(startSeconds: 5, endSeconds: 9)],
        ),
      ], gainDb: 6);

      await expectPlaysToTheEnd(parts.single);
    });

    test('a cut shorter than a second plays to its end on an iPhone', () async {
      final parts = await export(recording, const [
        SegmentExportSpec(startSeconds: 3, endSeconds: 3.6),
      ]);

      await expectPlaysToTheEnd(parts.single);
    });

    test(
      'the louder parts of a split play to their end on an iPhone',
      () async {
        final parts = await export(recording, const [
          SegmentExportSpec(startSeconds: 0, endSeconds: 8),
          SegmentExportSpec(startSeconds: 8, endSeconds: 20),
        ], gainDb: 6);

        for (final part in parts) {
          await expectPlaysToTheEnd(part);
        }
      },
    );

    test('an imported 44.1 kHz stereo file made louder keeps its sampling '
        'rate, its channels and its quality', () async {
      final imported = '${dir.path}/imported.m4a';
      await writeToneM4a(imported, seconds: 10, sampleRate: 44100, channels: 2);

      final parts = await export(
        imported,
        const [SegmentExportSpec(startSeconds: 0, endSeconds: 10)],
        gainDb: 6,
        boostOnly: true,
      );

      expect(
        await largestFrameBytes(parts.single.localFilePath),
        lessThanOrEqualTo(768 * 2),
      );
      final written = await readSystemAudioFormat(parts.single.localFilePath);
      expect(written?.sampleRate, 44100);
      expect(written?.channels, 2);
      expect(
        await measuredBitRate(parts.single.localFilePath),
        closeTo(128000, 16000),
      );
      expect(
        await measuredDurationSeconds(parts.single.localFilePath),
        closeTo(10, 0.064),
      );
    });

    test('a split that cannot read its source fails before writing its '
        'first piece, reading it once', () async {
      final before = dir.listSync().map((f) => f.path).toSet();
      var reads = 0;

      await expectLater(
        export(
          recording,
          const [
            SegmentExportSpec(startSeconds: 0, endSeconds: 8),
            SegmentExportSpec(startSeconds: 8, endSeconds: 8.6),
          ],
          readFormat: (path) async {
            reads++;
            return null;
          },
        ),
        throwsException,
      );
      expect(dir.listSync().map((f) => f.path).toSet(), before);
      expect(reads, 1);
    });

    test('a plain cut still works when the source cannot be read', () async {
      final parts = await export(recording, const [
        SegmentExportSpec(startSeconds: 0, endSeconds: 8),
        SegmentExportSpec(startSeconds: 8, endSeconds: 20),
      ], readFormat: _unreadable);

      expect(
        await measuredDurationSeconds(parts.last.localFilePath),
        closeTo(12, 0.25),
      );
    });
  });
}

Future<AudioFormat?> _appRecording(String _) async =>
    const AudioFormat(sampleRate: 16000, channels: 1);

Future<AudioFormat?> _unreadable(String _) async => null;
