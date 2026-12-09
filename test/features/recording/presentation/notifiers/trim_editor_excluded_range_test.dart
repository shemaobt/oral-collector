import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/joined_audio_exporter.dart';
import 'package:oral_collector/features/recording/data/services/local_segment_exporter.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/trim_edit_decision.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

import '../../../../support/system_ffmpeg.dart';

const _recordingId = 'rec-1';
const _total = Duration(seconds: 60);

class _QuietSyncNotifier extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
  @override
  Future<void> processQueue() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late String sourcePath;
  late AppDatabase db;
  late LocalRecordingRepository repo;
  JoinKeptRangesRequest? joinRequest;
  ExportLocalSegmentsRequest? exportRequest;

  setUp(() async {
    joinRequest = null;
    exportRequest = null;
    docs = Directory.systemTemp.createTempSync('trim_excluded_range_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    sourcePath = '${docs.path}/story.m4a';
    await writeToneM4a(sourcePath, seconds: 60);

    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: const Value(_recordingId),
        projectId: const Value('proj'),
        genreId: const Value('g0'),
        title: const Value('Story'),
        durationSeconds: const Value(60.0),
        fileSizeBytes: Value(File(sourcePath).lengthSync()),
        format: const Value('m4a'),
        localFilePath: Value(sourcePath),
        uploadStatus: const Value('local'),
        cleaningStatus: const Value('cleaned'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
  });

  tearDown(() async {
    await db.close();
    docs.deleteSync(recursive: true);
  });

  Future<TrimEditorNotifier> openEditor({Duration total = _total}) async {
    final c = ProviderContainer(
      overrides: [
        localRecordingRepositoryProvider.overrideWithValue(repo),
        syncNotifierProvider.overrideWith(_QuietSyncNotifier.new),
        joinedAudioExporterProvider.overrideWithValue((request) {
          joinRequest = request;
          return exportJoinedKeptRanges(request, runner: runSystemFFmpeg);
        }),
        localSegmentExporterProvider.overrideWithValue((request) {
          exportRequest = request;
          return exportLocalSegments(request, runner: runSystemFFmpeg);
        }),
      ],
    );
    addTearDown(c.dispose);
    final notifier = c.read(trimEditorProvider(_recordingId).notifier);
    await notifier.load(isWeb: false);
    notifier.completeLoad(totalDuration: total);
    return notifier;
  }

  double fraction(num seconds) => seconds / _total.inSeconds;

  bool exclude(TrimEditorNotifier n, num from, num to) =>
      n.confirmExcludedRange(
        startFraction: fraction(from),
        endFraction: fraction(to),
      );

  List<(double, double)> asSeconds(List<KeptRange> ranges) => [
    for (final r in ranges) (r.startSeconds, r.endSeconds),
  ];

  test('Confirming handles dragged to 18 s and 32 s excludes that range '
      'without adding a split mark', () async {
    final n = await openEditor();

    final accepted = exclude(n, 18, 32);

    final state = n.state;
    expect(accepted, isTrue);
    expect(state.excludedRanges, hasLength(1));
    expect(state.excludedRanges.single.startFraction * 60, closeTo(18, 0.001));
    expect(state.excludedRanges.single.endFraction * 60, closeTo(32, 0.001));
    expect(state.splitPoints, isEmpty);
    expect(state.segmentCount, 1);
  });

  test(
    'Removing the stretch keeps 0-18 s and 32-60 s of the recording',
    () async {
      final n = await openEditor();
      exclude(n, 18, 32);

      final outcome = await n.saveSplit(
        isWeb: false,
        localeTag: 'pt',
        mode: TrimSaveMode.removeStretch,
      );

      expect(outcome, isA<TrimSaveSucceeded>());
      expect(asSeconds(joinRequest!.keptRanges), [(0.0, 18.0), (32.0, 60.0)]);
    },
  );

  test('Split marks and the segment card\'s exclude toggle keep working '
      'beside an excluded range', () async {
    final n = await openEditor();
    n.setSplitPoints([fraction(40)]);
    exclude(n, 18, 32);

    final excluded = n.toggleExclude(1);
    final afterExclude = n.state.excludedSegments;
    final restored = n.toggleExclude(1);

    expect(excluded, isTrue);
    expect(afterExclude, {1});
    expect(restored, isTrue);
    expect(n.state.excludedSegments, isEmpty);
    expect(n.state.splitPoints, [fraction(40)]);
    expect(n.state.excludedRanges, hasLength(1));
  });

  test('Keeping the segments separate cuts one recording per kept part, '
      'each with its segment\'s taxonomy override', () async {
    final n = await openEditor();
    n.setSplitPoints([fraction(40)]);
    n.setSegmentTaxonomy(
      index: 0,
      genreId: 'g9',
      subcategoryId: null,
      registerId: null,
    );
    exclude(n, 18, 32);

    await n.saveSplit(isWeb: false, localeTag: 'pt', mode: TrimSaveMode.split);

    final parts = [
      for (final s in exportRequest!.segments)
        (s.startSeconds, s.endSeconds, s.genreOverride),
    ];
    expect(parts, [(0.0, 18.0, 'g9'), (32.0, 40.0, 'g9'), (40.0, 60.0, 'g0')]);
  });

  test('A division made on «Onde divide?» changes nothing «Cortar» saves: '
      'keeping the parts separate still makes 0-18 s and 32-60 s', () async {
    final n = await openEditor();
    n.divideAt(const Duration(seconds: 40));
    exclude(n, 18, 32);

    final outcome = await n.saveSplit(
      isWeb: false,
      localeTag: 'pt',
      mode: TrimSaveMode.split,
      withDivisions: false,
    );

    expect((outcome as TrimSaveSucceeded).keptCount, 2);
    expect(
      [for (final s in exportRequest!.segments) (s.startSeconds, s.endSeconds)],
      [(0.0, 18.0), (32.0, 60.0)],
    );
  });

  test('Two overlapping ranges count as one excluded stretch', () async {
    final n = await openEditor();
    exclude(n, 10, 30);
    exclude(n, 20, 40);

    final outcome = await n.saveSplit(
      isWeb: false,
      localeTag: 'pt',
      mode: TrimSaveMode.removeStretch,
    );

    expect((outcome as TrimSaveSucceeded).excludedCount, 1);
    expect(asSeconds(joinRequest!.keptRanges), [(0.0, 10.0), (40.0, 60.0)]);
  });

  List<(double, double)> keptSeconds(TrimEditorNotifier n) => [
    for (final p in n.state.keptParts)
      (
        double.parse((p.startFraction * 60).toStringAsFixed(3)),
        double.parse((p.endFraction * 60).toStringAsFixed(3)),
      ),
  ];

  test('Two ranges 100 ms apart leave no kept part between them', () async {
    final n = await openEditor();
    exclude(n, 10, 20);

    exclude(n, 20.1, 30);

    expect(keptSeconds(n), [(0.0, 10.0), (30.0, 60.0)]);
  });

  test('A range ending 100 ms before the end leaves no tail', () async {
    final n = await openEditor();

    exclude(n, 20, 59.9);

    expect(keptSeconds(n), [(0.0, 20.0)]);
  });

  test('A range starting 100 ms after the start leaves no head', () async {
    final n = await openEditor();

    exclude(n, 0.1, 30);

    expect(keptSeconds(n), [(30.0, 60.0)]);
  });

  test('A range ending 50 ms before a split mark leaves no part beside the '
      'mark', () async {
    final n = await openEditor();
    n.setSplitPoints([fraction(40)]);

    exclude(n, 20, 39.95);

    expect(keptSeconds(n), [(0.0, 20.0), (40.0, 60.0)]);
  });

  test('A kept part of exactly 250 ms is left alone', () async {
    final n = await openEditor();

    exclude(n, 20, 59.75);

    expect(keptSeconds(n), [(0.0, 20.0), (59.75, 60.0)]);
  });

  group('on a 192 s recording', () {
    const long = Duration(seconds: 192);
    double at(num seconds) => seconds / 192;
    double seconds(double fraction) => fraction * 192;

    test('the start asked at 177.9 s stops at 177.75 s, 250 ms before an end '
        'at 178 s', () async {
      final n = await openEditor(total: long);
      n.setEnd(at(178));

      n.setStart(at(177.9));

      expect(seconds(n.state.startFraction), closeTo(177.75, 1e-6));
      expect(seconds(n.state.endFraction), closeTo(178, 1e-6));
    });

    test('the end asked at 12.1 s stops at 12.25 s, 250 ms after a start '
        'at 12 s', () async {
      final n = await openEditor(total: long);
      n.setStart(at(12));

      n.setEnd(at(12.1));

      expect(seconds(n.state.endFraction), closeTo(12.25, 1e-6));
      expect(seconds(n.state.startFraction), closeTo(12, 1e-6));
    });

    test('with the start at 12 s and the end at 178 s, 2:46 stays', () async {
      final n = await openEditor(total: long);

      n.setStart(at(12));
      n.setEnd(at(178));

      expect(n.state.keptDuration, const Duration(seconds: 166));
    });

    test('moving the start off 0:00 allows saving, and moving it back to 0:00 '
        'does not', () async {
      final n = await openEditor(total: long);

      n.setStart(at(12));
      final movedOff = n.state.decision.canSave;
      n.setStart(0);

      expect(movedOff, isTrue);
      expect(n.state.decision.canSave, isFalse);
    });

    void takeOut(TrimEditorNotifier n, num from, num to) =>
        n.confirmExcludedRange(startFraction: at(from), endFraction: at(to));

    double shown(double fraction) =>
        double.parse(seconds(fraction).toStringAsFixed(3));

    List<(double, double)> takenOutSeconds(TrimEditorNotifier n) => [
      for (final r in n.state.takenOut)
        (shown(r.startFraction), shown(r.endFraction)),
    ];

    test('«Desfazer» on the stretch 70-92 s leaves only 120-130 s taken out, '
        'and saving over joins 0-120 s and 130-192 s', () async {
      await writeToneM4a(sourcePath, seconds: 192);
      final n = await openEditor(total: long);
      takeOut(n, 70, 92);
      takeOut(n, 120, 130);

      n.bringBack(n.state.takenOut.first);
      await n.saveSplit(
        isWeb: false,
        localeTag: 'pt',
        mode: TrimSaveMode.removeStretch,
      );

      expect(takenOutSeconds(n), [(120.0, 130.0)]);
      expect(asSeconds(joinRequest!.keptRanges), [
        (0.0, 120.0),
        (130.0, 192.0),
      ]);
    });

    test('two overlapping stretches are one stretch, and «Desfazer» brings '
        'both back', () async {
      final n = await openEditor(total: long);
      takeOut(n, 70, 92);
      takeOut(n, 85, 100);

      final rows = takenOutSeconds(n);
      n.bringBack(n.state.takenOut.single);

      expect(rows, [(70.0, 100.0)]);
      expect(n.state.takenOut, isEmpty);
    });

    test('with the ends at 12 s and 178 s and 70-92 s taken out, 12-70 s and '
        '92-178 s stay and «Fica com» is 2:24', () async {
      final n = await openEditor(total: long);
      n.setStart(at(12));
      n.setEnd(at(178));

      takeOut(n, 70, 92);

      expect(
        [
          for (final p in n.state.keptParts)
            (shown(p.startFraction), shown(p.endFraction)),
        ],
        [(12.0, 70.0), (92.0, 178.0)],
      );
      expect(n.state.keptShown, const Duration(minutes: 2, seconds: 24));
    });

    test('with the start at 12.6 s and the end at 178.2 s «Fica com» is 2:46, '
        'the end as shown less the start as shown, and the save keeps the exact '
        'times', () async {
      await writeToneM4a(sourcePath, seconds: 192);
      final n = await openEditor(total: long);

      n.setStart(at(12.6));
      n.setEnd(at(178.2));
      await n.saveSplit(
        isWeb: false,
        localeTag: 'pt',
        mode: TrimSaveMode.removeStretch,
      );

      expect(n.state.keptShown, const Duration(minutes: 2, seconds: 46));
      expect(asSeconds(joinRequest!.keptRanges), [(12.6, 178.2)]);
    });

    List<(double, double)> keptAt(TrimEditorNotifier n) => [
      for (final p in n.state.keptParts)
        (shown(p.startFraction), shown(p.endFraction)),
    ];

    test('a stretch ending 100 ms before an end at 178 s reaches the end, '
        'and keeping the parts separate saves one recording', () async {
      await writeToneM4a(sourcePath, seconds: 192);
      final n = await openEditor(total: long);
      n.setEnd(at(178));

      takeOut(n, 70, 177.9);
      final outcome = await n.saveSplit(
        isWeb: false,
        localeTag: 'pt',
        mode: TrimSaveMode.split,
      );

      expect((outcome as TrimSaveSucceeded).mode, TrimSaveMode.removeStretch);
      expect(asSeconds(joinRequest!.keptRanges), [(0.0, 70.0)]);
    });

    test(
      'an end moved to 100 ms after the stretch 70-92 s lands on 92 s',
      () async {
        final n = await openEditor(total: long);
        takeOut(n, 70, 92);

        n.setEnd(at(92.1));

        expect(keptAt(n), [(0.0, 70.0)]);
      },
    );

    test(
      'a stretch starting 100 ms after a start at 12 s reaches the start',
      () async {
        final n = await openEditor(total: long);
        n.setStart(at(12));

        takeOut(n, 12.1, 30);

        expect(keptAt(n), [(30.0, 192.0)]);
      },
    );

    test('stretches 70.6-92.4 s and 85-100.5 s count once, as shown, 1:10 to '
        '1:40', () async {
      final n = await openEditor(total: long);
      takeOut(n, 70.6, 92.4);
      takeOut(n, 85, 100.5);

      expect(n.state.keptShown, const Duration(minutes: 2, seconds: 42));
    });

    test('only the part of a stretch between the ends counts', () async {
      final n = await openEditor(total: long);
      takeOut(n, 5, 20);
      n.setStart(at(12));

      expect(n.state.keptShown, const Duration(minutes: 2, seconds: 52));
    });

    test('«Trecho de» is «Acaba» as shown less «Começa» as shown', () async {
      final n = await openEditor(total: long);

      final length = n.state.shownLength((start: at(70.6), end: at(92.4)));

      expect(length, const Duration(seconds: 22));
    });

    group('with the ends at 12 s and 178 s, the stretch offered', () {
      Future<List<double>> offeredAt(
        num playhead, {
        bool with70To92Out = false,
      }) async {
        final n = await openEditor(total: long);
        n.setStart(at(12));
        n.setEnd(at(178));
        if (with70To92Out) takeOut(n, 70, 92);
        final draft = n.state.offeredStretch(
          Duration(milliseconds: (playhead * 1000).round()),
        );
        return [shown(draft.start), shown(draft.end)];
      }

      test('with the playhead at 60 s is 55-65 s', () async {
        expect(await offeredAt(60), [55.0, 65.0]);
      });

      test('with the playhead at 5 s, already taken off, is 12-17 s', () async {
        expect(await offeredAt(5), [12.0, 17.0]);
      });

      test('with the playhead at 176 s is 171-178 s', () async {
        expect(await offeredAt(176), [171.0, 178.0]);
      });

      test('and 70-92 s out, at 80 s is 65-70 s', () async {
        expect(await offeredAt(80, with70To92Out: true), [65.0, 70.0]);
      });

      test('and 70-92 s out, at 85 s is 92-97 s', () async {
        expect(await offeredAt(85, with70To92Out: true), [92.0, 97.0]);
      });

      test('and 70-92 s out, at 68 s is 63-70 s', () async {
        expect(await offeredAt(68, with70To92Out: true), [63.0, 70.0]);
      });
    });

    group('the stretch offered keeps its two discs apart', () {
      const apart = 0.15;
      Future<List<double>> offeredFor(
        Duration total,
        num playhead,
        double apart,
      ) async {
        final n = await openEditor(total: total);
        final draft = n.state.offeredStretch(
          Duration(milliseconds: (playhead * 1000).round()),
          apart: apart,
        );
        return [draft.start * total.inSeconds, draft.end * total.inSeconds];
      }

      test('on one hour it is as wide as the discs need', () async {
        final stretch = await offeredFor(const Duration(hours: 1), 1800, apart);

        expect(stretch[1] - stretch[0], closeTo(0.15 * 3600, 1));
        expect((stretch[0] + stretch[1]) / 2, closeTo(1800, 1));
      });

      test('on three minutes it stays 5 s each side', () async {
        final stretch = await offeredFor(const Duration(minutes: 3), 90, 0.05);

        expect(stretch, [85.0, 95.0]);
      });

      test('on 20 s it stays inside the recording, apart', () async {
        final stretch = await offeredFor(
          const Duration(seconds: 20),
          19,
          apart,
        );

        expect(stretch[1], 20.0);
        expect(stretch[0], greaterThanOrEqualTo(0.0));
        expect(stretch[1] - stretch[0], greaterThanOrEqualTo(0.15 * 20));
      });

      test('at the start of one hour it moves the end out', () async {
        final stretch = await offeredFor(const Duration(hours: 1), 0, apart);

        expect(stretch[0], 0.0);
        expect(stretch[1], closeTo(0.15 * 3600, 1));
      });
    });

    List<double> offer(TrimEditorNotifier n, num playhead) {
      final draft = n.state.offeredStretch(
        Duration(milliseconds: (playhead * 1000).round()),
      );
      return [shown(draft.start), shown(draft.end)];
    }

    test(
      'a start moved to 100 ms before the stretch 70-92 s lands on 70 s',
      () async {
        final n = await openEditor(total: long);
        takeOut(n, 70, 92);

        n.setStart(at(69.9));

        expect(keptAt(n), [(92.0, 192.0)]);
      },
    );

    test('divided at 60 s, at 60 s the stretch offered is 55-65 s across '
        'the division', () async {
      final n = await openEditor(total: long);
      n.setSplitPoints([at(60)]);

      expect(offer(n, 60), [55.0, 65.0]);
    });

    test('with 0-7 s out and the playhead at 2 s, 7-12 s is offered', () async {
      final n = await openEditor(total: long);
      takeOut(n, 0, 7);

      expect(offer(n, 2), [7.0, 12.0]);
    });

    test('with the ends at 12 s and 178 s and 171-178 s out, at 177 s '
        '166-171 s is offered', () async {
      final n = await openEditor(total: long);
      n.setStart(at(12));
      n.setEnd(at(178));
      takeOut(n, 171, 178);

      expect(offer(n, 177), [166.0, 171.0]);
    });

    test(
      'with 5-20 s out and the start moved to 12 s, 20-25 s is offered',
      () async {
        final n = await openEditor(total: long);
        takeOut(n, 5, 20);
        n.setStart(at(12));

        expect(offer(n, 12), [20.0, 25.0]);
      },
    );

    test('with 170-185 s out and the end moved to 178 s, 165-170 s is '
        'offered', () async {
      final n = await openEditor(total: long);
      takeOut(n, 170, 185);
      n.setEnd(at(178));

      expect(offer(n, 178), [165.0, 170.0]);
    });

    test('over random ends and stretches the offer never throws, is never '
        'empty and never holds audio already out', () async {
      final n = await openEditor(total: long);
      final random = Random(3182);
      for (var round = 0; round < 300; round++) {
        n.state.takenOut.forEach(n.bringBack);
        n.setStart(0);
        n.setEnd(1);
        n.setStart(random.nextDouble() * 0.3);
        n.setEnd(1 - random.nextDouble() * 0.3);
        for (var k = random.nextInt(4); k > 0; k--) {
          final from = random.nextDouble();
          takeOut(n, from * 192, (from + random.nextDouble() * 0.3) * 192);
        }
        final playhead = random.nextDouble() * 192;

        final draft = n.state.offeredStretch(
          Duration(milliseconds: (playhead * 1000).round()),
        );

        final reason = 'round $round, playhead $playhead';
        expect(draft.end, greaterThan(draft.start), reason: reason);
        expect(
          n.state.keptParts.any(
            (p) =>
                p.startFraction <= draft.start + 1e-9 &&
                draft.end <= p.endFraction + 1e-9,
          ),
          isTrue,
          reason: reason,
        );
      }
    });
  });
}
