import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/local_recording_to_entity.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/waveform_loader.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/excluded_range.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart'
    show isWebPlatformProvider;
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_state.dart';
import 'package:oral_collector/features/recording/presentation/trim_edit_decision.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_word_button.dart';

import '../../../support/text_scale.dart';

const _recordingId = 'rec-1';
const _saveOver = 'Salvar por cima';
const _saveAsNew = 'Salvar como nova';
const _stretch = [ExcludedRange(startFraction: 0.4, endFraction: 0.5)];

class _MockPlayer extends Mock implements AudioPlayer {}

class _FakeTrimEditorNotifier extends TrimEditorNotifier {
  _FakeTrimEditorNotifier({
    required LocalRecordingEntity recording,
    Set<int> excluded = const {},
    List<ExcludedRange> ranges = const [],
  }) : _recording = recording,
       _excluded = excluded,
       _ranges = ranges;

  final LocalRecordingEntity _recording;
  final Set<int> _excluded;
  final List<ExcludedRange> _ranges;
  final List<TrimSaveMode?> _savedWith = [];

  @override
  TrimEditorState build(String arg) => TrimEditorState(
    recording: _recording,
    isLoading: false,
    totalDuration: const Duration(seconds: 60),
    splitPoints: const [1 / 3, 1 / 2],
    excludedSegments: _excluded,
    excludedRanges: _ranges,
  );

  @override
  Future<void> load({required bool isWeb}) async {}
  @override
  void completeLoad({
    required Duration totalDuration,
    List<double> bars = const [],
  }) {}
  @override
  void setUnavailable(TrimUnavailable why) {}

  @override
  Future<TrimSaveOutcome> saveSplit({
    required bool isWeb,
    required String localeTag,
    TrimSaveMode? mode,
    bool withDivisions = true,
  }) async {
    _savedWith.add(mode);
    return const TrimSaveAborted();
  }
}

void main() {
  late AppDatabase db;
  late LocalRecordingEntity recording;
  late _MockPlayer player;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final repo = LocalRecordingRepository(db);
    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: const Value(_recordingId),
        projectId: const Value('proj'),
        genreId: const Value('g0'),
        title: const Value('Story'),
        durationSeconds: const Value(60.0),
        fileSizeBytes: const Value(1000),
        format: const Value('m4a'),
        localFilePath: const Value('/audio/in.m4a'),
        uploadStatus: const Value('local'),
        cleaningStatus: const Value('cleaned'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
    recording = localRecordingToEntity(
      (await repo.getRecordingById(_recordingId))!,
    );

    player = _MockPlayer();
    when(() => player.dispose()).thenAnswer((_) async {});
    when(() => player.stop()).thenAnswer((_) async {});
    when(() => player.pause()).thenAnswer((_) async {});
    when(
      () => player.setFilePath(any()),
    ).thenAnswer((_) async => const Duration(seconds: 60));
    when(() => player.duration).thenReturn(const Duration(seconds: 60));
    when(
      () => player.positionStream,
    ).thenAnswer((_) => Stream.value(Duration.zero));
    when(
      () => player.playerStateStream,
    ).thenAnswer((_) => const Stream<PlayerState>.empty());
  });

  tearDown(() => db.close());

  Future<void> pumpEditor(
    WidgetTester tester,
    _FakeTrimEditorNotifier fake, {
    bool isWeb = true,
  }) async {
    await pumpAtTextScale(
      tester,
      size: const Size(1200, 1600),
      locale: const Locale('pt'),
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        fileExistsProvider.overrideWithValue((_) async => true),
        waveformLoaderProvider.overrideWithValue(
          (path, {required int targetCount}) async =>
              List<double>.filled(targetCount, 0.5),
        ),
        isWebPlatformProvider.overrideWithValue(isWeb),
        trimEditorProvider.overrideWith(() => fake),
      ],
      child: const TrimEditorScreen(recordingId: _recordingId),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('under the wave, what stays leaves out the part taken out', (
    tester,
  ) async {
    final fake = _FakeTrimEditorNotifier(recording: recording, excluded: {1});
    await pumpEditor(tester, fake);

    expect(find.text('Fica com 0:50 de 1:00'), findsOneWidget);
  });

  testWidgets('on the phone, each option saves with its own mode and '
      '«Voltar» saves nothing and keeps the cut', (tester) async {
    final picks = {
      _saveOver: TrimSaveMode.removeStretch,
      _saveAsNew: TrimSaveMode.saveAsNew,
    };
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      ranges: _stretch,
    );
    await pumpEditor(tester, fake, isWeb: false);

    for (final label in [...picks.keys, 'Voltar']) {
      await tester.tap(find.widgetWithText(AppButton, 'Salvar'));
      await settle(tester);
      await tester.tap(find.widgetWithText(AppWordButton, 'Salvar'));
      await settle(tester);
      expect(find.text('Salvar o corte'), findsOneWidget);
      await tester.tap(find.text(label));
      await settle(tester);
    }

    expect(fake._savedWith, picks.values.toList());
    expect(find.text('Salvar o corte'), findsNothing);
    expect(find.text('Fica com 0:54'), findsOneWidget);
  });

  testWidgets('a save with split marks and nothing excluded asks «Dividir em '
      '3 gravações?» and splits', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('pt'));
    final fake = _FakeTrimEditorNotifier(recording: recording, excluded: {});
    await pumpEditor(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, 'Salvar 3 partes'));
    await settle(tester);

    expect(find.text(l10n.trim_webDivideBody(3)), findsOneWidget);
    expect(find.text(_saveOver), findsNothing);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_divide));
    await settle(tester);

    expect(fake._savedWith, [TrimSaveMode.split]);
  });
}
