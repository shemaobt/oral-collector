import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';

import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/joined_audio_exporter.dart';
import 'package:oral_collector/features/recording/data/services/waveform_loader.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_state.dart';
import 'package:oral_collector/features/recording/presentation/trim_edit_decision.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';

import '../../../support/text_scale.dart';

const _recordingId = 'rec-1';
const _takeOutStretch = 'Tirar um trecho';
const _takeOut = 'Tirar trecho';
const _stretchStart = 'Começo do trecho';
const _stretchEnd = 'Fim do trecho';

class _MockPlayer extends Mock implements AudioPlayer {}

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
  late _MockPlayer player;

  setUp(() => player = _MockPlayer());

  tearDown(() => db.close());

  Future<void> openEditor(WidgetTester tester, {required int seconds}) async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await LocalRecordingRepository(db).insertRecording(
      LocalRecordingsCompanion(
        id: const Value(_recordingId),
        projectId: const Value('proj'),
        genreId: const Value('g0'),
        title: const Value('Story'),
        durationSeconds: Value(seconds.toDouble()),
        fileSizeBytes: const Value(1000),
        format: const Value('m4a'),
        localFilePath: const Value('/audio/story.m4a'),
        uploadStatus: const Value('local'),
        cleaningStatus: const Value('cleaned'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
    final total = Duration(seconds: seconds);
    when(() => player.dispose()).thenAnswer((_) async {});
    when(() => player.stop()).thenAnswer((_) async {});
    when(() => player.pause()).thenAnswer((_) async {});
    when(() => player.play()).thenAnswer((_) async {});
    when(() => player.seek(any())).thenAnswer((_) async {});
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    when(() => player.setFilePath(any())).thenAnswer((_) async => total);
    when(() => player.duration).thenReturn(total);
    when(() => player.playing).thenReturn(false);
    when(
      () => player.positionStream,
    ).thenAnswer((_) => Stream.value(Duration.zero));
    when(
      () => player.playerStateStream,
    ).thenAnswer((_) => const Stream<PlayerState>.empty());

    await pumpAtTextScale(
      tester,
      size: const Size(400, 1600),
      locale: const Locale('pt'),
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        storytellerNamesProvider.overrideWith((ref) => const {}),
        recordingDetailProvider.overrideWith(_PlainDetail.new),
        localRecordingRepositoryProvider.overrideWithValue(
          LocalRecordingRepository(db),
        ),
        fileExistsProvider.overrideWithValue((_) async => true),
        joinedAudioExporterProvider.overrideWithValue(
          (request) => Completer<EditedAudio>().future,
        ),
        waveformLoaderProvider.overrideWithValue(
          (path, {required int targetCount}) async =>
              List<double>.filled(targetCount, 0.5),
        ),
      ],
      child: const TrimEditorScreen(recordingId: _recordingId),
    );
    await settle(tester);
  }

  TrimEditorState editorState(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(TrimEditorScreen)),
  ).read(trimEditorProvider(_recordingId));

  TrimEditorNotifier editor(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(TrimEditorScreen)),
  ).read(trimEditorProvider(_recordingId).notifier);

  Rect waveRect(WidgetTester tester) => tester.getRect(
    find.descendant(
      of: find.byType(CutWaveCard),
      matching: find.byType(SingleChildScrollView),
    ),
  );

  Future<void> placePlayheadAt(
    WidgetTester tester,
    num seconds,
    int total,
  ) async {
    final rect = waveRect(tester);
    await tester.tapAt(
      Offset(rect.left + rect.width * seconds / total, rect.center.dy),
    );
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  Future<void> dragDiscBy(
    WidgetTester tester,
    String label,
    double seconds,
    int total,
  ) async {
    final pxPerSecond = waveRect(tester).width / total;
    await tester.drag(
      find.bySemanticsLabel(label),
      Offset(seconds * pxPerSecond, 0),
    );
    await settle(tester);
  }

  double discsApart(WidgetTester tester) =>
      (tester.getCenter(find.bySemanticsLabel(_stretchEnd)).dx -
              tester.getCenter(find.bySemanticsLabel(_stretchStart)).dx)
          .abs();

  Future<void> takeOut18To32(WidgetTester tester) async {
    await placePlayheadAt(tester, 25, 60);
    await tapText(tester, _takeOutStretch);
    await dragDiscBy(tester, _stretchStart, -2, 60);
    await dragDiscBy(tester, _stretchEnd, 2, 60);
    await tapText(tester, _takeOut);
  }

  testWidgets('Pressing then cancelling «Tirar um trecho» takes nothing out', (
    tester,
  ) async {
    await openEditor(tester, seconds: 60);
    await placePlayheadAt(tester, 25, 60);
    await tapText(tester, _takeOutStretch);

    await tapText(tester, 'Cancelar');

    expect(editorState(tester).excludedRanges, isEmpty);
    expect(find.bySemanticsLabel(_stretchStart), findsNothing);
    expect(find.bySemanticsLabel(_stretchEnd), findsNothing);
  });

  testWidgets('A range that would leave nothing kept cannot be confirmed', (
    tester,
  ) async {
    await openEditor(tester, seconds: 8);
    await placePlayheadAt(tester, 4, 8);
    await tapText(tester, _takeOutStretch);
    expect(find.text('Começa 0:00'), findsOneWidget);
    expect(find.text('Acaba 0:08'), findsOneWidget);

    await tapText(tester, _takeOut);

    expect(find.text('Precisa sobrar um pedaço da gravação.'), findsOneWidget);
    expect(editorState(tester).excludedRanges, isEmpty);
  });

  testWidgets('The foot\'s «Cancelar» with the discs open takes nothing out '
      'and brings «Salvar» back', (tester) async {
    await openEditor(tester, seconds: 60);
    await placePlayheadAt(tester, 25, 60);
    await tapText(tester, _takeOutStretch);
    expect(find.text('Salvar'), findsNothing);

    await tapText(tester, 'Cancelar');

    expect(editorState(tester).excludedRanges, isEmpty);
    expect(find.bySemanticsLabel(_stretchStart), findsNothing);
    expect(find.text('Salvar'), findsOneWidget);
  });

  testWidgets('The foot\'s «Tirar trecho» with the discs at 18 s and 32 s '
      'takes that range out', (tester) async {
    await openEditor(tester, seconds: 60);

    await takeOut18To32(tester);

    final state = editorState(tester);
    expect(state.excludedRanges, hasLength(1));
    expect(state.excludedRanges.single.startFraction * 60, closeTo(18, 0.05));
    expect(state.excludedRanges.single.endFraction * 60, closeTo(32, 0.05));
    expect(state.splitPoints, isEmpty);
    expect(find.text('Tirado 0:18 a 0:32'), findsOneWidget);
  });

  testWidgets('While saving, «Tirar um trecho» cannot be opened', (
    tester,
  ) async {
    await openEditor(tester, seconds: 60);
    editor(tester).setStart(10 / 60);
    await settle(tester);

    unawaited(
      editor(tester).saveSplit(
        isWeb: false,
        localeTag: 'pt',
        mode: TrimSaveMode.removeStretch,
      ),
    );
    await settle(tester);
    await tester.tap(find.text(_takeOutStretch), warnIfMissed: false);
    await settle(tester);

    expect(editorState(tester).isSaving, isTrue);
    expect(find.bySemanticsLabel(_stretchStart), findsNothing);
  });

  testWidgets('Pressing «Tirar um trecho» with the playhead at 25 s of a 60 s '
      'recording marks «Começa 0:20» and «Acaba 0:30»', (tester) async {
    await openEditor(tester, seconds: 60);
    await placePlayheadAt(tester, 25, 60);

    await tapText(tester, _takeOutStretch);

    expect(find.text('Começa 0:20'), findsOneWidget);
    expect(find.text('Acaba 0:30'), findsOneWidget);
  });

  for (final playhead in [2, 5.1]) {
    testWidgets('With the playhead at $playhead s the stretch starts at 0:00', (
      tester,
    ) async {
      await openEditor(tester, seconds: 60);
      await placePlayheadAt(tester, playhead, 60);

      await tapText(tester, _takeOutStretch);

      expect(find.text('Começa 0:00'), findsOneWidget);
    });
  }

  testWidgets('The start disc cannot be dragged past the end disc', (
    tester,
  ) async {
    await openEditor(tester, seconds: 60);
    await placePlayheadAt(tester, 25, 60);
    await tapText(tester, _takeOutStretch);

    await dragDiscBy(tester, _stretchStart, 25, 60);

    expect(discsApart(tester), greaterThanOrEqualTo(44 - 0.5));
  });

  testWidgets('The end disc cannot be dragged back past the start disc', (
    tester,
  ) async {
    await openEditor(tester, seconds: 60);
    await placePlayheadAt(tester, 25, 60);
    await tapText(tester, _takeOutStretch);

    await dragDiscBy(tester, _stretchEnd, -25, 60);

    expect(discsApart(tester), greaterThanOrEqualTo(44 - 0.5));
  });

  testWidgets('Dragging the start disc moves the stretch\'s start from 20 s '
      'to 18 s', (tester) async {
    await openEditor(tester, seconds: 60);
    await placePlayheadAt(tester, 25, 60);
    await tapText(tester, _takeOutStretch);

    await dragDiscBy(tester, _stretchStart, -1.9, 60);

    expect(find.text('Começa 0:18'), findsOneWidget);
  });

  testWidgets('Each stretch taken out has its own row, and «Desfazer» on one '
      'brings back that stretch alone', (tester) async {
    await openEditor(tester, seconds: 60);
    await takeOut18To32(tester);
    await placePlayheadAt(tester, 50, 60);
    await tapText(tester, 'Tirar outro trecho');
    await tapText(tester, _takeOut);
    expect(find.text('Tirado 0:45 a 0:55'), findsOneWidget);

    await tester.tap(find.text('Desfazer').first);
    await settle(tester);

    expect(find.text('Tirado 0:18 a 0:32'), findsNothing);
    expect(find.text('Tirado 0:45 a 0:55'), findsOneWidget);
    expect(editorState(tester).excludedRanges, hasLength(1));
  });
}
