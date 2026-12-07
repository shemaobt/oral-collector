import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

import '../../../support/text_scale.dart';

const _id = 'rec-1';
const _total = Duration(minutes: 3, seconds: 12);

Duration _s(int seconds) => Duration(seconds: seconds);

class _FakePlayer extends Fake implements AudioPlayer {
  final asked = <String>[];
  Completer<void>? seeking;
  Completer<void>? settingVolume;

  @override
  bool playing = false;

  @override
  Duration position = Duration.zero;

  @override
  Duration get duration => _total;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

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
  }

  @override
  Future<void> dispose() async {}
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
    await pumpAtTextScale(
      tester,
      size: web ? const Size(1280, 800) : const Size(400, 1600),
      locale: const Locale('pt'),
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
      child: const TrimEditorScreen(recordingId: _id),
    );
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(TrimEditorScreen)));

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
    await tester.tap(find.bySemanticsLabel('Ouvir'));
    await settle(tester);
  }

  testWidgets('«Ouvir» before the start disc starts at the start disc', (
    tester,
  ) async {
    await openEditor(tester);
    editor(tester).setStart(at(10));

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

  testWidgets(
    'with nothing marked «Ouvir» plays from the playhead to the end',
    (tester) async {
      await openEditor(tester);
      player.position = _s(50);

      await listen(tester);

      expect(player.asked, ['play']);
    },
  );

  testWidgets('the web\'s editor plays what it played before', (tester) async {
    await openEditor(tester, web: true);
    takeOut(tester, 60, 70);
    editor(tester).setStart(at(10));

    await listen(tester);

    expect(player.asked, ['play']);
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
