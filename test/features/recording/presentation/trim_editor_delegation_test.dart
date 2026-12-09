/// Widget-delegation tests for TrimEditorScreen (ENG-193): the screen no longer
/// owns the save orchestration, so these pin that the action bar delegates to
/// TrimEditorNotifier and renders the outcome. The notifier is replaced by a
/// fake so the test exercises the widget wiring (button -> confirm -> saveSplit
/// -> snackbar) without the real orchestration. The failure path navigates
/// nowhere, so it needs no router.
library;

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/data/local_recording_to_entity.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/waveform_loader.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/volume_step.dart';
import 'package:oral_collector/features/recording/presentation/excluded_range.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart'
    show isWebPlatformProvider;
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_state.dart';
import 'package:oral_collector/features/recording/presentation/parts_screen.dart';
import 'package:oral_collector/features/recording/presentation/trim_edit_decision.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart'
    show kCutEndDiscKey, kCutStartDiscKey;
import 'package:oral_collector/features/recording/presentation/widgets/trim_waveform.dart';
import 'package:oral_collector/features/recording/presentation/widgets/volume_section.dart';
import 'package:oral_collector/features/recording/presentation/widgets/web_part_row.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';
import 'package:oral_collector/shared/widgets/app_shell.dart';
import 'package:oral_collector/shared/widgets/app_word_button.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';

import '../../../support/text_scale.dart';

const _recordingId = 'rec-1';

class _MockPlayer extends Mock implements AudioPlayer {}

class _PlainDetail extends RecordingDetailNotifier {
  @override
  RecordingDetailState build(String arg) => const RecordingDetailState();
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(
    genres: [
      Genre(id: 'g0', name: 'Folktale'),
      Genre(
        id: 'g1',
        name: 'Song',
        subcategories: [Subcategory(id: 's1', genreId: 'g1', name: 'Lullaby')],
      ),
    ],
  );
}

class _FakeTrimEditorNotifier extends TrimEditorNotifier {
  _FakeTrimEditorNotifier({
    required LocalRecordingEntity recording,
    required TrimSaveOutcome outcome,
    TrimSaveOutcome? resumed,
    bool isSaving = false,
    List<double> splitPoints = const [0.5],
    Set<int> excludedSegments = const {},
    double gainDb = 0,
    List<ExcludedRange> excludedRanges = const [],
  }) : _recording = recording,
       _excludedRanges = excludedRanges,
       _gainDb = gainDb,
       _outcome = outcome,
       _resumed = resumed,
       _isSaving = isSaving,
       _splitPoints = splitPoints,
       _excludedSegments = excludedSegments;

  // Private to satisfy avoid_public_notifier_properties; read in-file by tests.
  final LocalRecordingEntity _recording;
  final TrimSaveOutcome _outcome;
  final TrimSaveOutcome? _resumed;
  final bool _isSaving;
  final List<double> _splitPoints;
  final Set<int> _excludedSegments;
  final double _gainDb;
  final List<ExcludedRange> _excludedRanges;
  int _saveCalls = 0;
  final List<TrimSaveMode?> _modes = [];

  @override
  TrimEditorState build(String arg) => TrimEditorState(
    recording: _recording,
    isLoading: false,
    isSaving: _isSaving,
    totalDuration: const Duration(seconds: 10),
    splitPoints: _splitPoints,
    excludedSegments: _excludedSegments,
    gainDb: _gainDb,
    excludedRanges: _excludedRanges,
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
    _saveCalls++;
    _modes.add(mode);
    return _outcome;
  }

  @override
  Future<TrimSaveOutcome?> resumeServerSave() async => _resumed;

  @override
  Future<TrimSaveOutcome> saveParts({required String localeTag}) async {
    _saveCalls++;
    return _outcome;
  }
}

void main() {
  late AppDatabase db;
  late LocalRecordingRepository repo;
  late _MockPlayer player;
  late AppLocalizations l10n;
  late LocalRecordingEntity recording;

  setUpAll(() async {
    registerFallbackValue(Duration.zero);
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: const Value(_recordingId),
        projectId: const Value('proj'),
        genreId: const Value('g0'),
        title: const Value('Story'),
        durationSeconds: const Value(10.0),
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
    ).thenAnswer((_) async => const Duration(seconds: 10));
    when(() => player.duration).thenReturn(const Duration(seconds: 10));
    when(
      () => player.positionStream,
    ).thenAnswer((_) => Stream.value(Duration.zero));
    when(
      () => player.playerStateStream,
    ).thenAnswer((_) => const Stream<PlayerState>.empty());
  });

  tearDown(() => db.close());

  Future<void> pump(
    WidgetTester tester,
    _FakeTrimEditorNotifier fake, {
    bool isWeb = true,
    Size size = const Size(1200, 1600),
  }) async {
    await pumpAtTextScale(
      tester,
      size: size,
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        fileExistsProvider.overrideWithValue((_) async => true),
        waveformLoaderProvider.overrideWithValue(
          (path, {required int targetCount}) async =>
              List<double>.filled(targetCount, 0.5),
        ),
        isWebPlatformProvider.overrideWithValue(isWeb),
        storytellerNamesProvider.overrideWith((ref) => const {}),
        recordingDetailProvider.overrideWith(_PlainDetail.new),
        trimEditorProvider.overrideWith(() => fake),
        genreNotifierProvider.overrideWith(_Genres.new),
      ],
      child: const TrimEditorScreen(recordingId: _recordingId),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('a click on the wave plays from there, and «Divide at» divides '
      'there', (tester) async {
    final handle = tester.ensureSemantics();
    when(() => player.playing).thenReturn(false);
    when(() => player.seek(any())).thenAnswer((_) async {});
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    when(() => player.play()).thenAnswer((_) async {});
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
      ),
    );
    final wave = tester.getRect(find.byType(TrimWaveform));

    await tester.tapAt(wave.centerLeft + Offset(wave.width * 0.8, 0));
    await tester.pump();
    verify(() => player.seek(const Duration(seconds: 8))).called(1);
    verify(() => player.play()).called(1);

    await tester.tap(find.text(l10n.trim_divideAtTime('0:08')));
    await tester.pump();

    expect(
      find.bySemanticsLabel(l10n.trim_divisionDrag('0:08')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('while a part plays from its card, «Divide at» follows it and '
      'dividing stops it', (tester) async {
    final positions = StreamController<Duration>.broadcast();
    addTearDown(positions.close);
    when(() => player.positionStream).thenAnswer((_) => positions.stream);
    when(() => player.playing).thenReturn(false);
    when(() => player.seek(any())).thenAnswer((_) async {});
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    when(() => player.play()).thenAnswer((_) async {});
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
      ),
    );

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is RoundButton && w.semanticLabel == l10n.trim_listenPart(1),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    positions.add(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump();

    expect(find.text(l10n.trim_divideAtTime('0:02')), findsOneWidget);
    clearInteractions(player);

    await tester.tap(find.text(l10n.trim_divideAtTime('0:02')));
    await tester.pump();
    await tester.pump();

    verify(() => player.pause()).called(1);
    expect(
      find.descendant(
        of: find.byType(WebPartRow),
        matching: find.byWidgetPredicate(
          (w) => w is BrushSign && w.sign == Sign.pause,
        ),
      ),
      findsNothing,
    );
  });

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  testWidgets('a part\'s panel takes the place of the list; «Same as part 1» '
      'and «Done» give Part 2 the classification of Part 1', (tester) async {
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
      ),
    );

    await tapText(tester, l10n.trim_partSameAsRecording);
    expect(find.byType(WebPartRow), findsNothing);
    for (final choice in ['Song', 'Lullaby', 'Ceremonial']) {
      await tapText(tester, choice);
    }
    await tester.tap(find.bySemanticsLabel(l10n.trim_backToParts));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.trim_partSameAsRecording);
    await tapText(tester, l10n.trim_sameAsPart(1));
    await tapText(tester, l10n.trim_partDone);

    expect(find.byType(WebPartRow), findsNWidgets(2));
    expect(find.text('Song · Lullaby · Ceremonial'), findsNWidgets(2));
  });

  testWidgets('a new division while a part\'s panel is open brings the list '
      'back and clears the tick for all the parts', (tester) async {
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
      ),
    );
    await tester.tap(find.text(l10n.trim_partSameAsRecording).last);
    await tester.pumpAndSettle();
    await tapText(tester, l10n.trim_applyToAllParts);

    ProviderScope.containerOf(tester.element(find.byType(TrimEditorScreen)))
        .read(trimEditorProvider(_recordingId).notifier)
        .setSplitPoints([0.2, 0.5]);
    await tester.pumpAndSettle();

    expect(find.byType(WebPartRow), findsNWidgets(3));
    await tester.tap(find.text(l10n.trim_partSameAsRecording).last);
    await tester.pumpAndSettle();
    for (final choice in ['Song', 'Lullaby', 'Ceremonial', 'Done']) {
      await tapText(tester, choice);
    }
    expect(find.text('Song · Lullaby · Ceremonial'), findsOneWidget);
  });

  testWidgets('«Tirar» on the part that plays stops it', (tester) async {
    when(() => player.playing).thenReturn(false);
    when(() => player.seek(any())).thenAnswer((_) async {});
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    when(() => player.play()).thenAnswer((_) async {});
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
      ),
    );
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is RoundButton && w.semanticLabel == l10n.trim_listenPart(2),
      ),
    );
    await tester.pump();
    clearInteractions(player);

    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is AppWordButton &&
            w.semanticLabel == l10n.trim_partTakeOutLabel(2),
      ),
    );
    await tester.pump();

    verify(() => player.pause()).called(1);
  });

  for (final (width, beside) in [
    (1280.0, true),
    (800.0, false),
    (390.0, false),
  ]) {
    testWidgets('on the web at $width wide, the parts stand '
        '${beside ? 'beside' : 'under'} the wave, with no app bar', (
      tester,
    ) async {
      await pump(
        tester,
        _FakeTrimEditorNotifier(
          recording: recording,
          outcome: const TrimSaveAborted(),
        ),
        size: Size(width, 1600),
      );
      final wave = tester.getRect(find.byType(TrimWaveform));
      final part = tester.getRect(find.byType(WebPartRow).first);

      expect(part.left > wave.right, beside);
      expect(part.top > wave.bottom, !beside);
      expect(find.byType(AppBar), findsNothing);
      final title = tester.getRect(find.text(l10n.recording_editAudio));
      final back = tester.getRect(find.byType(RoundButton).first);
      expect(title.top - back.bottom, 10);
      expect(find.bySemanticsLabel(l10n.common_back), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('on the web under 1024 wide, «Salvar» scrolls out above the '
      'bottom bar', (tester) async {
    const height = 700.0;
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
      ),
      size: const Size(800, height),
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await tester.pumpAndSettle();

    expect(
      tester.getBottomLeft(find.byType(AppButton).last).dy,
      lessThanOrEqualTo(height - AppShell.scrollBottomPadding),
    );
  });

  testWidgets('«Juntar tudo de novo» leaves no «Partes» and only «Cancelar» '
      'and «Salvar», with nothing to save', (tester) async {
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
        splitPoints: const [0.3, 0.6],
        excludedSegments: const {2},
      ),
    );
    expect(find.text(l10n.trim_partsHeading), findsOneWidget);
    expect(find.text(l10n.trim_saveParts(2)), findsOneWidget);

    await tester.tap(find.text(l10n.trim_joinAll));
    await tester.pump();

    expect(find.text(l10n.trim_partsHeading), findsNothing);
    expect(find.text(l10n.trim_joinAll), findsNothing);
    expect(find.text(l10n.trim_partsHint), findsNothing);
    expect(find.text(l10n.common_cancel), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, l10n.common_save))
          .onPressed,
      isNull,
    );
  });

  testWidgets('«Tirar» makes the part «Tirada» and «Salvar» counts the parts '
      'kept; «Voltar» keeps it again', (tester) async {
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
        splitPoints: const [0.3, 0.6],
      ),
    );

    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is AppWordButton &&
            w.semanticLabel == l10n.trim_partTakeOutLabel(3),
      ),
    );
    await tester.pump();

    expect(find.text(l10n.trim_partOut), findsOneWidget);
    expect(find.text(l10n.trim_saveParts(2)), findsOneWidget);

    await tester.tap(find.text(l10n.common_back));
    await tester.pump();

    expect(find.text(l10n.trim_partOut), findsNothing);
    expect(find.text(l10n.trim_saveParts(3)), findsOneWidget);
  });

  testWidgets('a part under a second is listed as kept, as «Salvar» counts '
      'it', (tester) async {
    await pump(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
        splitPoints: const [0.5, 0.55],
      ),
    );

    expect(find.text(l10n.trim_partOut), findsNothing);
    expect(find.text(l10n.trim_saveParts(3)), findsOneWidget);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<GoRouter> pumpRouted(
    WidgetTester tester,
    _FakeTrimEditorNotifier fake, {
    bool isWeb = true,
    Locale locale = const Locale('en'),
  }) async {
    final router = GoRouter(
      initialLocation: isWeb
          ? '/recording/$_recordingId/trim'
          : '/recording/$_recordingId',
      routes: [
        GoRoute(
          path: '/recording/:id/trim',
          builder: (_, _) => const TrimEditorScreen(recordingId: _recordingId),
        ),
        GoRoute(
          path: '/recording/:id',
          builder: (_, s) => Text('page of ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/recording/:id/trim/divide',
          builder: (_, _) => const Text('divide'),
        ),
        GoRoute(path: '/recordings', builder: (_, _) => const Text('list')),
      ],
    );
    addTearDown(router.dispose);
    await pumpAtTextScale(
      tester,
      size: const Size(1280, 800),
      routerConfig: router,
      locale: locale,
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        fileExistsProvider.overrideWithValue((_) async => true),
        waveformLoaderProvider.overrideWithValue(
          (path, {required int targetCount}) async =>
              List<double>.filled(targetCount, 0.5),
        ),
        isWebPlatformProvider.overrideWithValue(isWeb),
        storytellerNamesProvider.overrideWith((ref) => const {}),
        recordingDetailProvider.overrideWith(_PlainDetail.new),
        trimEditorProvider.overrideWith(() => fake),
        genreNotifierProvider.overrideWith(_Genres.new),
      ],
    );
    if (!isWeb) unawaited(router.push('/recording/$_recordingId/trim'));
    await settle(tester);
    return router;
  }

  String location(GoRouter router) => router.state.uri.toString();

  testWidgets('on the web, «Salvar 2 partes» asks «Dividir em 2 gravações?»; '
      '«Dividir» lands on Gravações, and «Ver» opens the first part', (
    tester,
  ) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveSucceeded(
        mode: TrimSaveMode.split,
        keptCount: 2,
        excludedCount: 0,
        recordingIds: ['child-1', 'child-2'],
      ),
    );
    final router = await pumpRouted(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_saveParts(2)));
    await settle(tester);
    expect(find.text(l10n.trim_divideQuestion(2)), findsOneWidget);
    expect(find.text(l10n.trim_webDivideBody(2)), findsOneWidget);
    expect(fake._saveCalls, 0);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_divide));
    await settle(tester);

    expect(fake._saveCalls, 1);
    expect(location(router), '/recordings');
    expect(find.text(l10n.trim_dividedInto(2)), findsOneWidget);

    await tester.tap(find.text(l10n.common_see));
    await settle(tester);

    expect(location(router), '/recording/child-1');
  });

  testWidgets('on the web, with part 3 taken out, the question says part 3 '
      'is discarded', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveAborted(),
      splitPoints: const [0.3, 0.6],
      excludedSegments: const {2},
    );
    await pump(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_saveParts(2)));
    await tester.pump();

    expect(find.text(l10n.trim_divideQuestion(2)), findsOneWidget);
    expect(
      find.text(l10n.trim_webDivideBodyTakenOut(2, 1, '3')),
      findsOneWidget,
    );
  });

  testWidgets('on the web, a division not finished in time lands on '
      'Gravações saying it is not finished, never «Dividida», no «Ver»', (
    tester,
  ) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveStillRunning(),
    );
    final router = await pumpRouted(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_saveParts(2)));
    await settle(tester);
    await tester.tap(find.widgetWithText(AppButton, l10n.trim_divide));
    await settle(tester);

    expect(location(router), '/recordings');
    expect(find.text(l10n.trim_stillRunning), findsOneWidget);
    expect(find.text(l10n.trim_dividedInto(2)), findsNothing);
    expect(find.text(l10n.common_see), findsNothing);
  });

  testWidgets('on the web, a change of volume alone asks «Salvar o volume?» '
      'and lands on Gravações with «Volume salvo»', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveSucceeded(
        mode: TrimSaveMode.boostOnly,
        keptCount: 1,
        excludedCount: 0,
        recordingIds: ['child-1'],
      ),
      splitPoints: const [],
      gainDb: VolumeStep.louder.gainDb,
    );
    final router = await pumpRouted(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, l10n.common_save));
    await settle(tester);
    expect(find.text(l10n.trim_saveVolumeQuestion), findsOneWidget);
    expect(find.text(l10n.trim_saveVolumeBody), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text(l10n.trim_saveVolumeQuestion),
          matching: find.byType(Column),
        ),
        matching: find.widgetWithText(AppButton, l10n.common_save),
      ),
    );
    await settle(tester);

    expect(fake._saveCalls, 1);
    expect(location(router), '/recordings');
    expect(find.text(l10n.trim_volumeSaved), findsOneWidget);
  });

  testWidgets('on the web, a failed save keeps the editor and says «Não deu '
      'para salvar.»; «Tentar de novo» asks again before saving', (
    tester,
  ) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveFailed(ServerException(statusCode: 500)),
    );
    final router = await pumpRouted(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_saveParts(2)));
    await settle(tester);
    await tester.tap(find.widgetWithText(AppButton, l10n.trim_divide));
    await settle(tester);

    expect(location(router), '/recording/$_recordingId/trim');
    expect(find.text(l10n.trim_notSaved), findsOneWidget);

    await tester.tap(find.text(l10n.common_retry));
    await settle(tester);

    expect(find.text(l10n.trim_divideQuestion(2)), findsOneWidget);
    expect(fake._saveCalls, 1);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_divide));
    await settle(tester);

    expect(fake._saveCalls, 2);
  });

  testWidgets('on the web, while dividing, the clay disc says «Dividindo» '
      'beside «Dividindo, não feche a aba» switched off, and nothing in the '
      'editor answers', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveAborted(),
      isSaving: true,
    );
    await pump(tester, fake);

    expect(find.bySemanticsLabel(l10n.trim_splitting), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(
            find.widgetWithText(AppButton, l10n.trim_dividingDontClose),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byType(WebPartRow).first, warnIfMissed: false);
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
    }

    expect(find.text(l10n.trim_partsHeading), findsOneWidget);
    expect(find.text(l10n.trim_partTakenOut), findsNothing);
  });

  testWidgets('on the web, while only the volume saves, the disc says '
      '«Salvando» beside «Salvando, não feche a aba»', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveAborted(),
      isSaving: true,
      splitPoints: const [],
      gainDb: VolumeStep.louder.gainDb,
    );
    await pump(tester, fake);

    expect(find.bySemanticsLabel(l10n.trim_saving), findsOneWidget);
    expect(find.text(l10n.trim_savingDontClose), findsOneWidget);
    expect(find.text(l10n.trim_dividingDontClose), findsNothing);
  });

  testWidgets('on the web, «Tentar de novo» while the server still divides '
      'waits for it and lands on Gravações without asking again', (
    tester,
  ) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveFailed(ServerException(statusCode: 504)),
      resumed: const TrimSaveSucceeded(
        mode: TrimSaveMode.split,
        keptCount: 2,
        excludedCount: 0,
        recordingIds: ['child-1', 'child-2'],
      ),
    );
    final router = await pumpRouted(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_saveParts(2)));
    await settle(tester);
    await tester.tap(find.widgetWithText(AppButton, l10n.trim_divide));
    await settle(tester);
    await tester.tap(find.text(l10n.common_retry));
    await settle(tester);

    expect(fake._saveCalls, 1);
    expect(location(router), '/recordings');
    expect(find.text(l10n.trim_dividedInto(2)), findsOneWidget);
  });

  testWidgets('on the web, «Tentar de novo» after leaving the editor does '
      'nothing', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveFailed(ServerException(statusCode: 500)),
    );
    final router = await pumpRouted(tester, fake);

    await tester.tap(find.widgetWithText(AppButton, l10n.trim_saveParts(2)));
    await settle(tester);
    await tester.tap(find.widgetWithText(AppButton, l10n.trim_divide));
    await settle(tester);
    router.go('/recordings');
    await settle(tester);
    await tester.tap(find.text(l10n.common_retry));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(location(router), '/recordings');
    expect(fake._saveCalls, 1);
  });

  testWidgets('«Salvar 2 partes» › «Cancelar» saves nothing and «As partes» '
      'still lists the three parts', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveAborted(),
      splitPoints: const [0.3, 0.6],
      excludedSegments: const {2},
    );
    await pumpAtTextScale(
      tester,
      overrides: [trimEditorProvider.overrideWith(() => fake)],
      child: const PartsScreen(recordingId: _recordingId),
    );

    await tester.tap(find.text(l10n.trim_saveParts(2)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.trim_divideQuestion(2)), findsOneWidget);

    await tester.tap(find.text(l10n.common_cancel));
    await tester.pumpAndSettle();

    expect(fake._saveCalls, 0);
    expect(find.text(l10n.trim_divideQuestion(2)), findsNothing);
    for (final n in [1, 2, 3]) {
      expect(
        find.textContaining(l10n.trim_partNumber(n), findRichText: true),
        findsOneWidget,
      );
    }
  });

  testWidgets('«As partes» lists a part with under a second left as taken '
      'out, and saves the others', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveAborted(),
      splitPoints: const [0.3, 0.6],
      excludedRanges: const [
        ExcludedRange(startFraction: 0.34, endFraction: 0.6),
      ],
    );
    await pumpAtTextScale(
      tester,
      overrides: [trimEditorProvider.overrideWith(() => fake)],
      child: const PartsScreen(recordingId: _recordingId),
    );

    expect(find.text(l10n.trim_partTakenOut), findsOneWidget);
    expect(find.text(l10n.trim_saveParts(2)), findsOneWidget);
  });

  testWidgets('on the phone, «Tentar de novo» after a stretch was taken out '
      'since the failed volume save asks «Salvar o corte» first', (
    tester,
  ) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveFailed(ServerException(statusCode: 500)),
      splitPoints: const [0.3],
      gainDb: VolumeStep.louder.gainDb,
    );
    await pumpRouted(tester, fake, isWeb: false);
    await tester.tap(find.widgetWithText(AppButton, l10n.common_save));
    await settle(tester);
    await tester.tap(find.widgetWithText(AppWordButton, l10n.common_save));
    await settle(tester);

    fake.confirmExcludedRange(startFraction: 0.4, endFraction: 0.5);
    await settle(tester);
    await tester.tap(find.text(l10n.common_retry));
    await settle(tester);

    expect(find.text(l10n.trim_saveWithoutPartsQuestion), findsNothing);
    expect(find.text(l10n.trim_saveCutTitle), findsOneWidget);
    expect(fake._modes, [TrimSaveMode.boostOnly]);
  });

  _FakeTrimEditorNotifier failingCut({
    bool cut = true,
    List<double> splitPoints = const [],
  }) => _FakeTrimEditorNotifier(
    recording: recording,
    outcome: const TrimSaveFailed(ServerException(statusCode: 500)),
    splitPoints: splitPoints,
    gainDb: VolumeStep.louder.gainDb,
    excludedRanges: [
      if (cut) const ExcludedRange(startFraction: 0.4, endFraction: 0.5),
    ],
  );

  Future<void> tapSave(WidgetTester tester) async {
    tester
        .widget<AppButton>(find.widgetWithText(AppButton, l10n.common_save))
        .onPressed!();
    await settle(tester);
  }

  for (final (what, mode, kept) in [
    ('only the volume', TrimSaveMode.boostOnly, '0:10'),
    ('a cut saved over', TrimSaveMode.removeStretch, '0:09'),
    ('a cut saved as new', TrimSaveMode.saveAsNew, '0:09'),
  ]) {
    testWidgets('on the phone, $what that fails keeps the editor as it was, '
        'and «Tentar de novo» saves it the same way without asking', (
      tester,
    ) async {
      final fake = failingCut(cut: mode != TrimSaveMode.boostOnly);
      final router = await pumpRouted(tester, fake, isWeb: false);
      await tapSave(tester);
      final pick = switch (mode) {
        TrimSaveMode.saveAsNew => l10n.trim_saveAsNew,
        TrimSaveMode.removeStretch => l10n.trim_saveOver,
        _ => null,
      };
      if (pick != null) await tester.tap(find.text(pick));
      await settle(tester);

      expect(location(router), '/recording/$_recordingId/trim');
      expect(find.text(l10n.trim_notSaved), findsOneWidget);
      expect(find.text(l10n.trim_cutKeeps(kept)), findsOneWidget);
      expect(
        tester
            .widget<AppSelector>(
              find.descendant(
                of: find.byType(VolumeSection),
                matching: find.byType(AppSelector),
              ),
            )
            .selectedIndex,
        VolumeStep.louder.index,
      );

      await tester.tap(find.text(l10n.common_retry));
      await settle(tester);

      expect(find.text(l10n.trim_saveCutTitle), findsNothing);
      expect(find.text(l10n.trim_saveWithoutPartsQuestion), findsNothing);
      expect(fake._modes, [mode, mode]);
    });
  }

  testWidgets('on the phone, with a division, «Salvar» asks once: «Tentar de '
      'novo» after a failed save does not ask again', (tester) async {
    final fake = failingCut(splitPoints: const [0.3]);
    await pumpRouted(tester, fake, isWeb: false);
    await tapSave(tester);

    expect(find.text(l10n.trim_saveWithoutPartsQuestion), findsOneWidget);
    expect(find.text(l10n.trim_saveOver), findsNothing);
    expect(fake._saveCalls, 0);

    await tester.tap(find.widgetWithText(AppWordButton, l10n.common_save));
    await settle(tester);
    await tester.tap(find.text(l10n.trim_saveOver));
    await settle(tester);
    await tester.tap(find.text(l10n.common_retry));
    await settle(tester);

    expect(find.text(l10n.trim_saveWithoutPartsQuestion), findsNothing);
    expect(fake._modes, [
      TrimSaveMode.removeStretch,
      TrimSaveMode.removeStretch,
    ]);
  });

  testWidgets('on the phone, «Salvar» on the question saves and leaves as '
      'without it', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveSucceeded(
        mode: TrimSaveMode.boostOnly,
        keptCount: 1,
        excludedCount: 0,
      ),
      splitPoints: const [0.3],
      gainDb: VolumeStep.louder.gainDb,
    );
    final router = await pumpRouted(tester, fake, isWeb: false);
    await tapSave(tester);
    await tester.tap(find.widgetWithText(AppWordButton, l10n.common_save));
    await settle(tester);

    expect(fake._modes, [TrimSaveMode.boostOnly]);
    expect(location(router), '/recording/$_recordingId');
  });

  testWidgets('on the phone, leaving the editor after a failed save takes '
      '«Tentar de novo» away with it', (tester) async {
    final fake = failingCut();
    final router = await pumpRouted(tester, fake, isWeb: false);
    await tapSave(tester);
    await tester.tap(find.text(l10n.trim_saveOver));
    await settle(tester);

    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    expect(find.text(l10n.common_retry), findsNothing);

    await settle(tester);

    expect(location(router), '/recording/$_recordingId');
    expect(find.text(l10n.common_retry), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on the phone, a screen opened over the editor after a failed '
      'save takes «Tentar de novo» away', (tester) async {
    final fake = failingCut();
    final router = await pumpRouted(tester, fake, isWeb: false);
    await tapSave(tester);
    await tester.tap(find.text(l10n.trim_saveOver));
    await settle(tester);

    unawaited(router.push('/recording/$_recordingId/trim/divide'));
    await settle(tester);

    expect(find.text('divide'), findsOneWidget);
    expect(find.text(l10n.common_retry), findsNothing);
  });

  testWidgets('on the phone, going elsewhere after a failed save takes '
      '«Tentar de novo» away', (tester) async {
    final fake = failingCut();
    final router = await pumpRouted(tester, fake, isWeb: false);
    await tapSave(tester);
    await tester.tap(find.text(l10n.trim_saveOver));
    await settle(tester);

    router.go('/recordings');
    await settle(tester);

    expect(find.text('list'), findsOneWidget);
    expect(find.text(l10n.common_retry), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on the phone, «Salvar» after a failed save takes the failed '
      'notice down, so the way picked next is the one saved', (tester) async {
    final fake = failingCut();
    await pumpRouted(tester, fake, isWeb: false);
    await tapSave(tester);
    await tester.tap(find.text(l10n.trim_saveOver));
    await settle(tester);

    await tapSave(tester);

    expect(find.text(l10n.trim_saveCutTitle), findsOneWidget);
    expect(find.text(l10n.common_retry), findsNothing);

    await tester.tap(find.text(l10n.trim_saveAsNew));
    await settle(tester);

    expect(fake._modes, [TrimSaveMode.removeStretch, TrimSaveMode.saveAsNew]);
  });

  Future<GoRouter> saveOnPhone(
    WidgetTester tester,
    TrimSaveMode mode, {
    String? pick,
  }) async {
    final router = await pumpRouted(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: TrimSaveSucceeded(
          mode: mode,
          keptCount: 1,
          excludedCount: 1,
          recordingIds: const ['new-1'],
        ),
        splitPoints: const [],
        gainDb: VolumeStep.louder.gainDb,
        excludedRanges: [
          if (pick != null)
            const ExcludedRange(startFraction: 0.4, endFraction: 0.5),
        ],
      ),
      isWeb: false,
    );
    await tester.tap(find.widgetWithText(AppButton, l10n.common_save));
    await settle(tester);
    if (pick != null) await tester.tap(find.text(pick));
    await settle(tester);
    return router;
  }

  testWidgets('on the phone, a cut saved over lands on the recording\'s page '
      'with «Corte salvo»', (tester) async {
    final router = await saveOnPhone(
      tester,
      TrimSaveMode.removeStretch,
      pick: l10n.trim_saveOver,
    );

    expect(location(router), '/recording/$_recordingId');
    expect(find.text(l10n.trim_cutSaved), findsOneWidget);
  });

  testWidgets('on the phone, a cut saved as new lands on the original\'s page '
      'with «Salva como nova gravação», and «Ver» opens the new one', (
    tester,
  ) async {
    final router = await saveOnPhone(
      tester,
      TrimSaveMode.saveAsNew,
      pick: l10n.trim_saveAsNew,
    );

    expect(location(router), '/recording/$_recordingId');
    expect(find.text(l10n.trim_savedAsNewRecording), findsOneWidget);

    await tester.tap(find.text(l10n.common_see));
    await settle(tester);

    expect(location(router), '/recording/new-1');
  });

  testWidgets('on the phone, a volume saved alone lands on the recording\'s '
      'page with «Volume ajustado»', (tester) async {
    final router = await saveOnPhone(tester, TrimSaveMode.boostOnly);

    expect(location(router), '/recording/$_recordingId');
    expect(find.text(l10n.trim_volumeAdjusted), findsOneWidget);
  });

  testWidgets('while saving, the action button is disabled and shows the '
      'saving label', (tester) async {
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveAborted(),
      isSaving: true,
    );
    await pump(tester, fake, isWeb: false);

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, l10n.trim_savingCut),
    );
    expect(button.onPressed, isNull);
    expect(
      tester
          .widget<RoundButton>(
            find.byWidgetPredicate(
              (w) => w is RoundButton && w.semanticLabel == l10n.common_close,
            ),
          )
          .onPressed,
      isNull,
    );
    expect(fake._saveCalls, 0);
  });

  Future<(GoRouter, _FakeTrimEditorNotifier)> openOnPhone(
    WidgetTester tester, {
    bool isSaving = false,
    double gainDb = 0,
    Locale locale = const Locale('en'),
    TrimSaveOutcome outcome = const TrimSaveAborted(),
  }) async {
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: outcome,
      splitPoints: const [],
      isSaving: isSaving,
      gainDb: gainDb,
    );
    final router = await pumpRouted(tester, fake, isWeb: false, locale: locale);
    return (router, fake);
  }

  Future<void> tapClose(WidgetTester tester) async {
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is RoundButton && w.semanticLabel == l10n.common_close,
      ),
    );
    await settle(tester);
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  for (final (way, leave) in [
    ('the close disc', tapClose),
    ('the system back', systemBack),
  ]) {
    testWidgets('after a change, $way asks «Leave without saving?»: '
        '«Continue» keeps the change, «Leave without saving» leaves and saves '
        'nothing', (tester) async {
      final (router, fake) = await openOnPhone(tester);
      await tester.tap(find.text(l10n.trim_volumeLouder));
      await settle(tester);

      await leave(tester);

      expect(find.text('Leave without saving?'), findsOneWidget);
      expect(find.text('The cut you made will be lost.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await settle(tester);

      expect(find.text('Leave without saving?'), findsNothing);
      expect(location(router), '/recording/$_recordingId/trim');
      expect(
        tester.widget<VolumeSection>(find.byType(VolumeSection)).step,
        VolumeStep.louder,
      );

      await leave(tester);
      await tester.tap(
        find.widgetWithText(AppWordButton, 'Leave without saving'),
      );
      await settle(tester);

      expect(location(router), '/recording/$_recordingId');
      expect(fake._saveCalls, 0);
    });
  }

  for (final (language, from, pull, title) in [
    ('en', 5.0, 200.0, 'Leave without saving?'),
    ('ar', 1275.0, -200.0, 'الخروج بدون حفظ؟'),
  ]) {
    testWidgets(
      'after a change, the iPhone\'s swipe from the leading edge asks ($language)',
      (tester) async {
        final (router, _) = await openOnPhone(
          tester,
          gainDb: VolumeStep.louder.gainDb,
          locale: Locale(language),
        );

        await tester.dragFrom(const Offset(640, 400), Offset(pull, 0));
        await settle(tester);
        expect(find.text(title), findsNothing);

        await tester.dragFrom(Offset(from, 400), Offset(pull, 0));
        await settle(tester);

        expect(find.text(title), findsOneWidget);
        expect(location(router), '/recording/$_recordingId/trim');
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets(
    'after a change, a short fast flick from the edge asks',
    (tester) async {
      await openOnPhone(tester, gainDb: VolumeStep.louder.gainDb);

      await tester.flingFrom(const Offset(5, 400), const Offset(55, 0), 2000);
      await settle(tester);

      expect(find.text('Leave without saving?'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('with nothing changed, the close disc leaves at once', (
    tester,
  ) async {
    final (router, _) = await openOnPhone(tester);

    await tapClose(tester);

    expect(find.text('Leave without saving?'), findsNothing);
    expect(location(router), '/recording/$_recordingId');
  });

  testWidgets('while a change saves, the system back leaves nothing and asks '
      'nothing', (tester) async {
    final (router, _) = await openOnPhone(
      tester,
      isSaving: true,
      gainDb: VolumeStep.louder.gainDb,
    );

    await systemBack(tester);

    expect(find.text('Leave without saving?'), findsNothing);
    expect(location(router), '/recording/$_recordingId/trim');
  });

  for (final fails in [false, true]) {
    testWidgets('back right after «Save» asks nothing; once the player '
        '${fails ? 'fails to stop, back asks' : 'stops, the save leaves'}', (
      tester,
    ) async {
      final stopped = Completer<void>();
      when(() => player.stop()).thenAnswer((_) async {
        await stopped.future;
        if (fails) throw PlatformException(code: 'stop');
      });
      final errors = <Object>[];
      final (router, _) = await openOnPhone(
        tester,
        gainDb: VolumeStep.louder.gainDb,
        outcome: const TrimSaveSucceeded(
          mode: TrimSaveMode.boostOnly,
          keptCount: 1,
          excludedCount: 0,
        ),
      );
      await runZonedGuarded(() => tapSave(tester), (e, _) => errors.add(e));

      await systemBack(tester);
      expect(find.text('Leave without saving?'), findsNothing);

      stopped.complete();
      await settle(tester);
      expect(errors, hasLength(fails ? 1 : 0));
      if (fails) {
        await systemBack(tester);
        expect(find.text('Leave without saving?'), findsOneWidget);
      } else {
        expect(location(router), '/recording/$_recordingId');
      }
    });
  }

  testWidgets('while «Salvar» waits for the player to stop, «Dividir em '
      'partes», «Tirar um trecho» and the handles change nothing', (
    tester,
  ) async {
    final stopped = Completer<void>();
    when(() => player.stop()).thenAnswer((_) => stopped.future);
    final (router, _) = await openOnPhone(
      tester,
      gainDb: VolumeStep.louder.gainDb,
      outcome: const TrimSaveSucceeded(
        mode: TrimSaveMode.boostOnly,
        keptCount: 1,
        excludedCount: 0,
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TrimEditorScreen)),
    );
    await tapSave(tester);

    await tester.tap(find.text(l10n.trim_divideIntoParts));
    await settle(tester);
    await tester.tap(find.text(l10n.trim_takeOutStretch));
    await settle(tester);
    await tester.drag(find.byKey(kCutStartDiscKey), const Offset(40, 0));
    await settle(tester);
    await tester.drag(find.byKey(kCutEndDiscKey), const Offset(-40, 0));
    await settle(tester);
    await tester.tap(find.text(l10n.trim_volumeQuieter));
    await settle(tester);

    expect(find.text('divide'), findsNothing);
    expect(location(router), '/recording/$_recordingId/trim');
    expect(find.text(l10n.trim_markStretchHint), findsNothing);
    final state = container.read(trimEditorProvider(_recordingId));
    expect(state.startFraction, 0);
    expect(state.endFraction, 1);
    expect(state.gainDb, VolumeStep.louder.gainDb);

    stopped.complete();
    await settle(tester);
    expect(location(router), '/recording/$_recordingId');
  });

  testWidgets('while «Salvar» waits for the player to stop, «Desfazer» on a '
      'stretch taken out brings nothing back', (tester) async {
    final stopped = Completer<void>();
    when(() => player.stop()).thenAnswer((_) => stopped.future);
    final fake = _FakeTrimEditorNotifier(
      recording: recording,
      outcome: const TrimSaveAborted(),
      splitPoints: const [],
      gainDb: VolumeStep.louder.gainDb,
      excludedRanges: const [
        ExcludedRange(startFraction: 0.4, endFraction: 0.5),
      ],
    );
    await pumpRouted(tester, fake, isWeb: false);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TrimEditorScreen)),
    );
    await tapSave(tester);
    await tester.tap(find.text(l10n.trim_saveOver));
    await settle(tester);

    await tester.tap(find.text(l10n.common_undo));
    await settle(tester);

    expect(
      container.read(trimEditorProvider(_recordingId)).excludedRanges,
      hasLength(1),
    );
    stopped.complete();
    await settle(tester);
  });

  testWidgets('on the web, «Cancel» after a change leaves with no question', (
    tester,
  ) async {
    final router = await pumpRouted(
      tester,
      _FakeTrimEditorNotifier(
        recording: recording,
        outcome: const TrimSaveAborted(),
      ),
    );

    await tester.tap(find.widgetWithText(AppButton, l10n.common_cancel));
    await settle(tester);

    expect(find.text('Leave without saving?'), findsNothing);
    expect(location(router), '/recording/$_recordingId');
  });
}
