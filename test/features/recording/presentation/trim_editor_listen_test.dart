import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/waveform_loader.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart'
    show isWebPlatformProvider;
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';

import '../../../support/text_scale.dart';

const _id = 'rec-1';
const _total = Duration(minutes: 3, seconds: 12);

Duration _s(int seconds) => Duration(seconds: seconds);

class _FakePlayer extends Fake implements AudioPlayer {
  final asked = <String>[];
  Completer<void>? seeking;
  Completer<void>? settingVolume;
  final _positions = StreamController<Duration>.broadcast();

  @override
  bool playing = false;

  @override
  Duration position = Duration.zero;

  @override
  Duration get duration => _total;

  @override
  Stream<Duration> get positionStream => _positions.stream;

  @override
  Stream<Duration> createPositionStream({
    int steps = 800,
    Duration minPeriod = const Duration(milliseconds: 200),
    Duration maxPeriod = const Duration(milliseconds: 200),
  }) => _positions.stream;

  @override
  Stream<PlayerState> get playerStateStream => const Stream.empty();

  @override
  Future<Duration?> setFilePath(
    String filePath, {
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async => _total;

  @override
  Future<void> setVolume(double volume) async => settingVolume?.future;

  @override
  Future<void> play() async {
    asked.add('play');
    playing = true;
  }

  @override
  Future<void> pause() async {
    asked.add('pause');
    playing = false;
  }

  @override
  Future<void> seek(Duration? to, {int? index}) async {
    asked.add('seek ${to!.inMilliseconds / 1000}');
    await seeking?.future;
    position = to;
    _positions.add(to);
  }

  @override
  Future<void> dispose() async {}

  void reach(Duration at) {
    position = at;
    _positions.add(at);
  }
}

class _PlainDetail extends RecordingDetailNotifier {
  @override
  RecordingDetailState build(String arg) => const RecordingDetailState();
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void main() {
  late AppDatabase db;
  late _FakePlayer player;

  tearDown(() => db.close());

  Future<void> openEditor(WidgetTester tester, {bool web = false}) async {
    player = _FakePlayer();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await LocalRecordingRepository(db).insertRecording(
      LocalRecordingsCompanion(
        id: const Value(_id),
        projectId: const Value('proj'),
        genreId: const Value('g0'),
        title: const Value('Story'),
        durationSeconds: Value(_total.inSeconds.toDouble()),
        fileSizeBytes: const Value(1000),
        format: const Value('m4a'),
        localFilePath: const Value('/audio/story.m4a'),
        uploadStatus: const Value('local'),
        cleaningStatus: const Value('cleaned'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
    final router = GoRouter(
      initialLocation: '/recording/$_id/trim',
      routes: [
        GoRoute(
          path: '/recording/:id/trim',
          builder: (_, _) => const TrimEditorScreen(recordingId: _id),
          routes: [
            GoRoute(path: 'divide', builder: (_, _) => const Text('dividing')),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpAtTextScale(
      tester,
      size: web ? const Size(1280, 800) : const Size(400, 1600),
      locale: const Locale('pt'),
      routerConfig: router,
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        storytellerNamesProvider.overrideWith((ref) => const {}),
        recordingDetailProvider.overrideWith(_PlainDetail.new),
        localRecordingRepositoryProvider.overrideWithValue(
          LocalRecordingRepository(db),
        ),
        fileExistsProvider.overrideWithValue((_) async => true),
        isWebPlatformProvider.overrideWithValue(web),
        waveformLoaderProvider.overrideWithValue(
          (path, {required int targetCount}) async =>
              List<double>.filled(targetCount, 0.5),
        ),
      ],
    );
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(TrimEditorScreen, skipOffstage: false)),
  );

  TrimEditorNotifier editor(WidgetTester tester) =>
      container(tester).read(trimEditorProvider(_id).notifier);

  double at(int seconds) => seconds / _total.inSeconds;

  void takeOut(WidgetTester tester, int from, int to) {
    expect(
      editor(
        tester,
      ).confirmExcludedRange(startFraction: at(from), endFraction: at(to)),
      isTrue,
    );
  }

  Future<void> listen(WidgetTester tester) async {
    player.asked.clear();
    await tester.tap(
      find.bySemanticsLabel(player.playing ? 'Pausar áudio' : 'Ouvir'),
    );
    await settle(tester);
  }

  Future<void> reach(WidgetTester tester, Duration position) async {
    player.reach(position);
    await tester.pump();
  }

  testWidgets('«Ouvir» before the start disc starts at the start disc', (
    tester,
  ) async {
    await openEditor(tester);
    editor(tester).setStart(at(10));

    await listen(tester);

    expect(player.asked, ['seek 10.0', 'play']);
  });

  testWidgets('playing reaches a stretch taken out and goes on after it '
      'without stopping', (tester) async {
    await openEditor(tester);
    takeOut(tester, 60, 70);
    await listen(tester);
    player.asked.clear();

    await reach(tester, _s(59));
    expect(player.asked, isEmpty);
    await reach(tester, _s(60));

    expect(player.asked, ['seek 70.0']);
    expect(player.playing, isTrue);
  });

  testWidgets('playing stops at the end disc, and «Ouvir» then starts again '
      'at the start disc', (tester) async {
    await openEditor(tester);
    editor(tester)
      ..setStart(at(10))
      ..setEnd(at(120));
    await listen(tester);
    player.asked.clear();

    await reach(tester, _s(120));
    await settle(tester);

    expect(player.asked, ['pause', 'seek 120.0']);
    expect(player.playing, isFalse);

    await listen(tester);

    expect(player.asked, ['seek 10.0', 'play']);
  });

  for (final (name, playhead, from) in [
    ('inside a stretch taken out', 65, 70),
    ('inside a stretch with nothing kept after it', 110, 10),
    ('after the end disc', 150, 10),
  ]) {
    testWidgets('«Ouvir» with the playhead $name starts at ${from}s', (
      tester,
    ) async {
      await openEditor(tester);
      takeOut(tester, 60, 70);
      takeOut(tester, 100, 120);
      editor(tester)
        ..setStart(at(10))
        ..setEnd(at(120));
      player.position = _s(playhead);

      await listen(tester);

      expect(player.asked, ['seek $from.0', 'play']);
    });
  }

  testWidgets('marks changed while it plays are followed from then on', (
    tester,
  ) async {
    await openEditor(tester);
    await listen(tester);
    player.asked.clear();

    takeOut(tester, 60, 70);
    await reach(tester, _s(61));
    expect(player.asked, ['seek 70.0']);

    final stretch = container(
      tester,
    ).read(trimEditorProvider(_id)).takenOut.single;
    editor(tester).bringBack(stretch);
    player.asked.clear();
    await reach(tester, _s(65));
    expect(player.asked, isEmpty);

    editor(tester).setEnd(at(80));
    await reach(tester, _s(81));
    expect(player.asked, ['pause', 'seek 80.0']);
  });

  testWidgets(
    'with nothing marked «Ouvir» plays from the playhead to the end',
    (tester) async {
      await openEditor(tester);
      player.position = _s(50);

      await listen(tester);
      await reach(tester, _total);

      expect(player.asked, ['play']);
    },
  );

  testWidgets('a playhead put in audio marked to leave stays there', (
    tester,
  ) async {
    await openEditor(tester);
    takeOut(tester, 60, 70);
    await listen(tester);
    player.asked.clear();

    final wave = tester.getRect(
      find.descendant(
        of: find.byType(CutWaveCard),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    await tester.tapAt(Offset(wave.left + wave.width * at(65), wave.center.dy));
    await settle(tester);

    expect(player.asked, ['pause', startsWith('seek ')]);
    expect(player.position.inMilliseconds, closeTo(65000, 1000));
  });

  testWidgets('listening changes no mark', (tester) async {
    await openEditor(tester);
    takeOut(tester, 60, 70);
    editor(tester)
      ..setStart(at(10))
      ..setEnd(at(120));
    final before = container(tester).read(trimEditorProvider(_id));

    await listen(tester);
    await reach(tester, _s(60));
    await reach(tester, _s(120));
    await settle(tester);

    final after = container(tester).read(trimEditorProvider(_id));
    expect(after.startFraction, before.startFraction);
    expect(after.endFraction, before.endFraction);
    expect(after.excludedRanges, before.excludedRanges);
  });

  testWidgets('what plays on «Dividir em partes» is left alone', (
    tester,
  ) async {
    await openEditor(tester);
    await listen(tester);
    await tester.tap(find.text('Dividir em partes'));
    await settle(tester);
    takeOut(tester, 60, 70);
    player.asked.clear();

    await reach(tester, _s(65));

    expect(player.asked, isEmpty);
  });

  testWidgets('the web\'s editor plays what it played before', (tester) async {
    await openEditor(tester, web: true);
    takeOut(tester, 60, 70);
    editor(tester).setStart(at(10));

    await listen(tester);
    await reach(tester, _s(65));

    expect(player.asked, ['play']);
  });

  testWidgets('audio still playing on return from «Dividir em partes» skips '
      'what is marked to leave', (tester) async {
    await openEditor(tester);
    await tester.tap(find.text('Dividir em partes'));
    await settle(tester);
    takeOut(tester, 60, 70);
    await player.play();
    GoRouter.of(tester.element(find.text('dividing'))).pop();
    await settle(tester);
    player.asked.clear();

    await reach(tester, _s(65));

    expect(player.asked, ['seek 70.0']);
  });

  testWidgets('audio past the end disc on return from «Dividir em partes» '
      'stops at the end disc', (tester) async {
    await openEditor(tester);
    editor(tester).setEnd(at(120));
    await listen(tester);
    await tester.tap(find.text('Dividir em partes'));
    await settle(tester);
    await reach(tester, _s(150));
    player.asked.clear();

    GoRouter.of(tester.element(find.text('dividing'))).pop();
    await settle(tester);

    expect(player.asked, ['pause', 'seek 120.0']);
  });

  testWidgets('leaving while «Ouvir» is still cueing plays nothing', (
    tester,
  ) async {
    await openEditor(tester);
    editor(tester).setStart(at(10));
    final seeking = player.seeking = Completer<void>();
    await listen(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    seeking.complete();
    await settle(tester);

    expect(player.asked, ['seek 10.0']);
  });

  testWidgets('leaving while «Ouvir» is still setting the volume plays '
      'nothing', (tester) async {
    await openEditor(tester);
    final settingVolume = player.settingVolume = Completer<void>();
    await listen(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    settingVolume.complete();
    await settle(tester);

    expect(player.asked, isEmpty);
  });
}
