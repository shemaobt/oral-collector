import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/local_segment_exporter.dart';
import 'package:oral_collector/features/recording/data/services/waveform_loader.dart';
import 'package:oral_collector/features/recording/presentation/divide_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/parts_screen.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';
import 'package:oral_collector/features/recording/presentation/widgets/divide_phone_body.dart';
import 'package:oral_collector/features/recording/presentation/widgets/ficha_step_frame.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_controls.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_word_button.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';

import '../../../support/router_app.dart' show FakeAuthNotifier, OnlineSync;

const _recordingId = 'rec-1';
const _total = Duration(minutes: 3);

class _MockPlayer extends Mock implements AudioPlayer {}

class _PlainDetail extends RecordingDetailNotifier {
  @override
  RecordingDetailState build(String arg) => const RecordingDetailState();
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(
    genres: [
      Genre(
        id: 'narrative',
        name: 'Narrative',
        subcategories: [
          Subcategory(
            id: 'origin',
            genreId: 'narrative',
            name: 'Origin / Creation Story',
          ),
        ],
      ),
      Genre(
        id: 'poetic',
        name: 'Poetic / Song',
        subcategories: [
          Subcategory(id: 's-lament', genreId: 'poetic', name: 'Lament'),
        ],
      ),
    ],
  );
}

void main() {
  late AppDatabase db;
  late _MockPlayer player;
  late int playersMade;
  late Duration position;
  late StreamController<Duration> positions;
  late StreamController<PlayerState> states;
  late List<String> asked;
  late bool playing;

  setUpAll(() => registerFallbackValue(Duration.zero));

  setUp(() async {
    playersMade = 0;
    position = Duration.zero;
    positions = StreamController<Duration>.broadcast();
    states = StreamController<PlayerState>.broadcast();
    asked = [];
    playing = false;
    player = _MockPlayer();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await LocalRecordingRepository(db).insertRecording(
      LocalRecordingsCompanion(
        id: const Value(_recordingId),
        projectId: const Value('proj'),
        genreId: const Value('narrative'),
        subcategoryId: const Value('origin'),
        registerId: const Value('casual'),
        secondaryGenreId: const Value('poetic'),
        secondarySubcategoryId: const Value('s-lament'),
        secondaryRegisterId: const Value('ceremonial'),
        durationSeconds: Value(_total.inSeconds.toDouble()),
        fileSizeBytes: const Value(1000),
        format: const Value('m4a'),
        localFilePath: const Value('/audio/story.m4a'),
        uploadStatus: const Value('local'),
        cleaningStatus: const Value('cleaned'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
    when(() => player.dispose()).thenAnswer((_) async {});
    when(() => player.pause()).thenAnswer((_) async {
      asked.add('pause');
      playing = false;
    });
    when(() => player.play()).thenAnswer((_) async {
      asked.add('play');
      playing = true;
    });
    when(() => player.seek(any())).thenAnswer((invocation) async {
      position = invocation.positionalArguments.first as Duration;
      asked.add('seek ${position.inSeconds}');
    });
    when(
      () => player.createPositionStream(
        minPeriod: any(named: 'minPeriod'),
        maxPeriod: any(named: 'maxPeriod'),
      ),
    ).thenAnswer((_) => positions.stream);
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    when(() => player.setFilePath(any())).thenAnswer((_) async => _total);
    when(() => player.duration).thenReturn(_total);
    when(() => player.position).thenAnswer((_) => position);
    when(() => player.playing).thenAnswer((_) => playing);
    when(() => player.positionStream).thenAnswer((_) => positions.stream);
    when(() => player.playerStateStream).thenAnswer((_) => states.stream);
  });

  tearDown(() async {
    await positions.close();
    await states.close();
    await db.close();
  });

  Future<void> openCut(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(400, 1600) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('the list')),
        GoRoute(
          path: '/recordings',
          builder: (_, _) => const Text('Gravações'),
        ),
        GoRoute(
          path: '/recording/:id',
          builder: (_, _) => const Text('the recording'),
        ),
        GoRoute(
          path: '/recording/:id/trim',
          builder: (_, state) =>
              TrimEditorScreen(recordingId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'divide',
              builder: (_, state) =>
                  DivideScreen(recordingId: state.pathParameters['id']!),
              routes: [
                GoRoute(
                  path: 'parts',
                  builder: (_, state) =>
                      PartsScreen(recordingId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPlayerFactoryProvider.overrideWithValue(() {
            playersMade++;
            return player;
          }),
          storytellerNamesProvider.overrideWith((ref) => const {}),
          genreNotifierProvider.overrideWith(_Genres.new),
          recordingDetailProvider.overrideWith(_PlainDetail.new),
          localRecordingRepositoryProvider.overrideWithValue(
            LocalRecordingRepository(db),
          ),
          fileExistsProvider.overrideWithValue((_) async => true),
          waveformLoaderProvider.overrideWithValue(
            (path, {required int targetCount}) async =>
                List<double>.filled(targetCount, 0.5),
          ),
          ...overrides,
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/recording/$_recordingId'));
    await tester.pumpAndSettle();
    unawaited(router.push('/recording/$_recordingId/trim'));
    await tester.pumpAndSettle();
  }

  VoidCallback? saveOnCut(WidgetTester tester) => tester
      .widget<AppButton>(find.widgetWithText(AppButton, 'Salvar').first)
      .onPressed;

  Future<void> tapWaveAt(WidgetTester tester, Duration at) async {
    final wave = tester.getRect(
      find
          .descendant(
            of: find.byType(CutWaveCard),
            matching: find.byType(SingleChildScrollView),
          )
          .last,
    );
    await tester.tapAt(
      Offset(
        wave.left + wave.width * at.inMilliseconds / _total.inMilliseconds,
        wave.center.dy,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openPartsDividedAt1(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    await openCut(tester, overrides: overrides);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');
    await tapText(tester, 'Continuar');
  }

  Future<void> tapPart(WidgetTester tester, int n) async {
    await tester.tap(find.textContaining('Parte $n').first);
    await tester.pumpAndSettle();
  }

  Finder disc(Sign sign) =>
      find.byWidgetPredicate((w) => w is RoundButton && w.sign == sign);

  testWidgets('from where «Cortar» listened, «Dividir aqui» divides and '
      '«Desfazer a última» takes it back; back on «Cortar» a division stays; '
      'one player plays, and leaving the editor frees it', (tester) async {
    await openCut(tester);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');

    await tapText(tester, 'Dividir aqui · 1:00');
    expect(find.bySemanticsLabel('Divisão em 1:00'), findsOneWidget);
    await tapText(tester, 'Desfazer a última');
    expect(find.text('Nenhuma divisão'), findsOneWidget);

    await tapText(tester, 'Dividir aqui · 1:00');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapText(tester, 'Dividir em partes');
    expect(find.text('1 divisão · 2 partes'), findsOneWidget);
    expect(playersMade, 1);

    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Sair sem salvar');
    expect(find.text('the recording'), findsOneWidget);
    verify(() => player.dispose()).called(1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('the list'), findsOneWidget);
  });

  testWidgets('with a division, the close disc of «Onde divide?» asks; '
      '«Continuar» stays there, «Sair sem salvar» leaves the editor', (
    tester,
  ) async {
    await openCut(tester);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');

    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    expect(find.text('Sair sem salvar?'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Continuar').last);
    await tester.pumpAndSettle();
    expect(find.text('Sair sem salvar?'), findsNothing);
    expect(find.text('1 divisão · 2 partes'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Sair sem salvar');
    expect(find.text('Sair sem salvar?'), findsNothing);
    expect(find.text('the recording'), findsOneWidget);
  });

  testWidgets('a division counts as a change on «Cortar» too', (tester) async {
    await openCut(tester);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();

    expect(find.text('Sair sem salvar?'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sair sem salvar?'), findsNothing);
    expect(find.byType(TrimEditorScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sair sem salvar?'), findsOneWidget);
  });

  testWidgets('with no change, the close disc of «Onde divide?» leaves the '
      'editor at once', (tester) async {
    await openCut(tester);
    await tapText(tester, 'Dividir em partes');

    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();

    expect(find.text('Sair sem salvar?'), findsNothing);
    expect(find.text('the recording'), findsOneWidget);
  });

  testWidgets('a division leaves «Salvar» off on «Cortar», and with a stretch '
      'out «Dividir em partes» stays there', (tester) async {
    await openCut(tester);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(saveOnCut(tester), isNull);

    ProviderScope.containerOf(tester.element(find.byType(TrimEditorScreen)))
        .read(trimEditorProvider(_recordingId).notifier)
        .confirmExcludedRange(startFraction: 0.1, endFraction: 0.2);
    await tester.pumpAndSettle();

    expect(saveOnCut(tester), isNotNull);
    await tapText(tester, 'Dividir em partes');
    expect(find.text('1 divisão · 2 partes'), findsOneWidget);
    expect(find.text('Parte 2'), findsOneWidget);
    expect(find.text('Parte 3'), findsNothing);
  });

  testWidgets('with a division and a stretch out, «Salvar» asks before the '
      'parts are lost: «Cancelar» keeps it all, «Salvar» goes on to the '
      'choice', (tester) async {
    await openCut(tester);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TrimEditorScreen)),
    );
    container
        .read(trimEditorProvider(_recordingId).notifier)
        .confirmExcludedRange(startFraction: 0.1, endFraction: 0.2);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppButton, 'Salvar').first);
    await tester.pumpAndSettle();

    expect(find.text('Salvar sem as partes?'), findsOneWidget);
    expect(
      find.text('A divisão em partes que você fez se perde.'),
      findsOneWidget,
    );
    expect(find.text('Salvar o corte'), findsNothing);

    await tester.tap(find.widgetWithText(AppButton, 'Cancelar'));
    await tester.pumpAndSettle();

    final kept = container.read(trimEditorProvider(_recordingId));
    expect(find.text('Salvar sem as partes?'), findsNothing);
    expect(find.byType(TrimEditorScreen), findsOneWidget);
    expect(kept.countedSplits, hasLength(1));
    expect(kept.excludedRanges, hasLength(1));
    expect(kept.isSaving, isFalse);

    await tester.tap(find.widgetWithText(AppButton, 'Salvar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppWordButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Salvar o corte'), findsOneWidget);
    expect(find.text('Salvar por cima'), findsOneWidget);
  });

  testWidgets('while «Dividir» saves, back leaves nothing; once saved, '
      'Gravações shows', (tester) async {
    final exported = Completer<List<SplitSegmentSpec>>();
    await openCut(
      tester,
      overrides: [
        authNotifierProvider.overrideWith(FakeAuthNotifier.new),
        syncNotifierProvider.overrideWith(OnlineSync.new),
        localSegmentExporterProvider.overrideWithValue((_) => exported.future),
      ],
    );
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');
    await tapText(tester, 'Continuar');
    await tapText(tester, 'Salvar 2 partes');
    await tapText(tester, 'Dividir');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Voltar para as divisões'));
    await tester.pumpAndSettle();
    expect(find.text('As partes'), findsOneWidget);

    exported.complete(const [
      SplitSegmentSpec(
        id: 'c0',
        title: 'Story',
        localFilePath: '/out/0.m4a',
        durationSeconds: 60,
        fileSizeBytes: 10,
      ),
    ]);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gravações'), findsOneWidget);
    expect(find.text('Dividida em 2 gravações'), findsOneWidget);
  });

  testWidgets('a tap on a part opens its sheet with its times and length; '
      'close goes back to the parts', (tester) async {
    await openPartsDividedAt1(tester);

    await tapPart(tester, 2);
    expect(find.text('1:00 – 3:00'), findsOneWidget);
    expect(find.text('2 minutos'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    expect(find.text('2 minutos'), findsNothing);
    expect(find.text('As partes'), findsOneWidget);
  });

  testWidgets('«Ouvir a parte» plays from the part\'s start, shows pause, and '
      'stops at its end', (tester) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);
    clearInteractions(player);

    await tester.tap(find.bySemanticsLabel('Ouvir a parte 2'));
    await tester.pumpAndSettle();
    verify(() => player.seek(const Duration(minutes: 1))).called(1);
    verify(() => player.play()).called(1);
    states.add(PlayerState(true, ProcessingState.ready));
    await tester.pumpAndSettle();
    expect(disc(Sign.pause), findsOneWidget);

    positions.add(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    verifyNever(() => player.pause());
    positions.add(_total);
    await tester.pumpAndSettle();
    verify(() => player.pause()).called(1);
  });

  testWidgets('«Tirar esta parte» closes the sheet and the row reads taken '
      'out; «Voltar» on its sheet brings it back', (tester) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);

    await tapText(tester, 'Tirar esta parte');
    expect(find.text('2 minutos'), findsNothing);
    expect(find.text('Tirada: não vira gravação'), findsOneWidget);

    await tapPart(tester, 2);
    expect(find.text('Tirar esta parte'), findsNothing);
    await tapText(tester, 'Voltar');
    expect(find.text('Tirada: não vira gravação'), findsNothing);
    expect(find.text('Tirar esta parte'), findsOneWidget);
  });

  testWidgets('«Tirar esta parte» on the only part kept is refused and the '
      'part stays kept', (tester) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);
    await tapText(tester, 'Tirar esta parte');
    await tapPart(tester, 1);

    await tapText(tester, 'Tirar esta parte');

    expect(find.text('Precisa sobrar uma parte da gravação.'), findsOneWidget);
    expect(find.text('Tirada: não vira gravação'), findsOneWidget);
    expect(find.text('Tirar esta parte'), findsOneWidget);
  });

  Finder sameAsRecording() =>
      find.bySemanticsLabel(RegExp(r'^Igual à gravação\.'));

  Finder otherClassification() =>
      find.bySemanticsLabel(RegExp('^Outra classificação'));

  testWidgets('«Outra classificação» asks genre, subcategory and speech and '
      'the row reads them; «Igual à gravação» gives the part the recording\'s '
      'again', (tester) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);
    expect(
      find.text('Narrativa · História de Origem / Criação · Informal'),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(sameAsRecording()),
      isSemantics(isSelected: true),
    );

    await tester.tap(otherClassification());
    await tester.pumpAndSettle();
    await tapText(tester, 'Poético');
    await tapText(tester, 'Lamento');
    await tapText(tester, 'Formal / Oficial');

    expect(find.text('Poético · Lamento · Formal / Oficial'), findsOneWidget);
    expect(
      tester.getSemantics(otherClassification()),
      isSemantics(isSelected: true),
    );

    await tester.tap(sameAsRecording());
    await tester.pumpAndSettle();
    expect(find.text('Poético · Lamento · Formal / Oficial'), findsNothing);
    expect(
      tester.getSemantics(sameAsRecording()),
      isSemantics(isSelected: true),
    );
  });

  testWidgets('the list of parts names a part\'s genre by its short name', (
    tester,
  ) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);
    await tester.tap(otherClassification());
    await tester.pumpAndSettle();
    await tapText(tester, 'Poético');
    await tapText(tester, 'Lamento');
    await tapText(tester, 'Formal / Oficial');
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();

    expect(find.text('Poético · Lamento · Formal / Oficial'), findsOneWidget);
  });

  testWidgets('«Outra classificação» hides only the last answer that would '
      'equal the recording\'s other classification, and writes nothing '
      'before it', (tester) async {
    await (db.update(db.localRecordings)
          ..where((r) => r.id.equals(_recordingId)))
        .write(const LocalRecordingsCompanion(registerId: Value('ceremonial')));
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);
    await tester.tap(otherClassification());
    await tester.pumpAndSettle();
    await tapText(tester, 'Poético');
    await tapText(tester, 'Lamento');

    expect(find.text('Cerimonial'), findsNothing);
    expect(find.text('Formal / Oficial'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(sameAsRecording()),
      isSemantics(isSelected: true),
    );
  });

  testWidgets('«Outra classificação» pauses the part playing', (tester) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);
    await tester.tap(find.bySemanticsLabel('Ouvir a parte 2'));
    await tester.pumpAndSettle();
    clearInteractions(player);

    await tester.tap(otherClassification());
    await tester.pumpAndSettle();

    verify(() => player.pause()).called(1);
  });

  testWidgets('two quick taps on «Ouvir a parte» leave nothing playing after '
      'the sheet closes', (tester) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 1);
    final sought = Completer<void>();
    when(() => player.seek(any())).thenAnswer((_) => sought.future);
    await tester.tap(find.bySemanticsLabel('Ouvir a parte 1'));
    await tester.tap(find.bySemanticsLabel('Ouvir a parte 1'));
    sought.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    clearInteractions(player);

    positions.add(_total);
    await tester.pumpAndSettle();
    verifyNever(() => player.pause());
  });

  testWidgets('a part left out by a cut offers neither «Voltar» nor «Tirar '
      'esta parte»', (tester) async {
    await openPartsDividedAt1(tester);
    ProviderScope.containerOf(tester.element(find.byType(PartsScreen)))
        .read(trimEditorProvider(_recordingId).notifier)
        .confirmExcludedRange(startFraction: 1 / 3, endFraction: 1);
    await tester.pumpAndSettle();

    await tapPart(tester, 2);
    clearInteractions(player);
    await tester.tap(find.bySemanticsLabel('Ouvir a parte 2'));
    await tester.pumpAndSettle();

    expect(find.text('0 segundos'), findsOneWidget);
    expect(find.text('Voltar'), findsNothing);
    expect(find.text('Tirar esta parte'), findsNothing);
    verifyNever(() => player.seek(any()));
    verifyNever(() => player.play());
  });

  for (final (cut, left) in [(1 / 3, 'emptied'), (60.5 / 180, 'a sliver')]) {
    testWidgets('a part taken out and then left $left by a cut offers neither '
        '«Ouvir», «Voltar» nor «Tirar esta parte»', (tester) async {
      await openPartsDividedAt1(tester);
      await tapPart(tester, 2);
      await tapText(tester, 'Tirar esta parte');
      ProviderScope.containerOf(tester.element(find.byType(PartsScreen)))
          .read(trimEditorProvider(_recordingId).notifier)
          .confirmExcludedRange(startFraction: cut, endFraction: 1);
      await tester.pumpAndSettle();

      await tapPart(tester, 2);
      clearInteractions(player);
      await tester.tap(find.bySemanticsLabel('Ouvir a parte 2'));
      await tester.pumpAndSettle();

      expect(find.text('Voltar'), findsNothing);
      expect(find.text('Tirar esta parte'), findsNothing);
      verifyNever(() => player.seek(any()));
      verifyNever(() => player.play());
    });
  }

  testWidgets('a part a cut leaves under a second offers neither «Ouvir», '
      '«Voltar» nor «Tirar esta parte»', (tester) async {
    await openPartsDividedAt1(tester);
    ProviderScope.containerOf(tester.element(find.byType(PartsScreen)))
        .read(trimEditorProvider(_recordingId).notifier)
        .confirmExcludedRange(startFraction: 60.5 / 180, endFraction: 1);
    await tester.pumpAndSettle();

    await tapPart(tester, 2);
    clearInteractions(player);
    await tester.tap(find.bySemanticsLabel('Ouvir a parte 2'));
    await tester.pumpAndSettle();

    expect(find.text('Voltar'), findsNothing);
    expect(find.text('Tirar esta parte'), findsNothing);
    verifyNever(() => player.seek(any()));
    verifyNever(() => player.play());
  });

  testWidgets('a part with a stretch cut inside it counts and plays only what '
      'stays, skipping the stretch', (tester) async {
    await openPartsDividedAt1(tester);
    ProviderScope.containerOf(tester.element(find.byType(PartsScreen)))
        .read(trimEditorProvider(_recordingId).notifier)
        .confirmExcludedRange(startFraction: 2 / 3, endFraction: 5 / 6);
    await tester.pumpAndSettle();
    await tapPart(tester, 2);
    expect(find.text('1 minuto'), findsOneWidget);
    clearInteractions(player);

    await tester.tap(find.bySemanticsLabel('Ouvir a parte 2'));
    await tester.pumpAndSettle();
    verify(() => player.seek(const Duration(minutes: 1))).called(1);
    positions.add(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    verify(
      () => player.seek(const Duration(minutes: 2, seconds: 30)),
    ).called(1);
    verifyNever(() => player.pause());
    positions.add(_total);
    await tester.pumpAndSettle();
    verify(() => player.pause()).called(1);
  });

  testWidgets('«Outra classificação» closed after the genre leaves the part '
      'as it was', (tester) async {
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);
    await tester.tap(otherClassification());
    await tester.pumpAndSettle();
    await tapText(tester, 'Poético');

    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(sameAsRecording()),
      isSemantics(isSelected: true),
    );
  });

  testWidgets('«Outra classificação» offers a genre whose subcategory is still '
      'to be chosen', (tester) async {
    await (db.update(
      db.localRecordings,
    )..where((r) => r.id.equals(_recordingId))).write(
      const LocalRecordingsCompanion(
        secondarySubcategoryId: Value(null),
        secondaryRegisterId: Value('casual'),
      ),
    );
    await openPartsDividedAt1(tester);
    await tapPart(tester, 2);

    await tester.tap(otherClassification());
    await tester.pumpAndSettle();

    expect(find.text('Poético'), findsOneWidget);
  });

  testWidgets('the recording\'s disc in the questions stops when they close', (
    tester,
  ) async {
    when(
      () => player.playerState,
    ).thenReturn(PlayerState(false, ProcessingState.ready));
    await openPartsDividedAt1(
      tester,
      overrides: [audioPathResolverProvider.overrideWithValue((p) async => p)],
    );
    final beneath = ProviderScope.containerOf(
      tester.element(find.byType(PartsScreen)),
    ).listen(recordingPlayerProvider(_recordingId), (_, _) {});
    addTearDown(beneath.close);
    await tapPart(tester, 2);
    await tester.tap(otherClassification());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PlayPauseDisc));
    await tester.pumpAndSettle();
    verify(() => player.play()).called(1);
    clearInteractions(player);

    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();

    verify(() => player.pause()).called(1);
  });

  testWidgets('the questions name the narrator known only by id, never '
      '«Sem narrador»', (tester) async {
    await (db.update(db.localRecordings)
          ..where((r) => r.id.equals(_recordingId)))
        .write(const LocalRecordingsCompanion(storytellerId: Value('st-1')));
    await openPartsDividedAt1(
      tester,
      overrides: [
        storytellerByIdProvider.overrideWith(
          (ref, id) async => Storyteller(
            id: id,
            projectId: 'proj',
            name: 'Dona Ana',
            sex: StorytellerSex.female,
            externalAcceptanceConfirmed: true,
            createdAt: DateTime.utc(2026),
          ),
        ),
      ],
    );
    await tapPart(tester, 2);

    await tester.tap(otherClassification());
    await tester.pumpAndSettle();

    final frame = find.byType(FichaStepFrame);
    expect(
      find.descendant(of: frame, matching: find.textContaining('Dona Ana')),
      findsOneWidget,
    );
    expect(find.textContaining('Sem narrador'), findsNothing);
  });

  testWidgets('the questions say nothing of a narrator still loading', (
    tester,
  ) async {
    await (db.update(db.localRecordings)
          ..where((r) => r.id.equals(_recordingId)))
        .write(const LocalRecordingsCompanion(storytellerId: Value('st-1')));
    await openPartsDividedAt1(
      tester,
      overrides: [
        storytellerByIdProvider.overrideWith(
          (ref, id) => Completer<Storyteller?>().future,
        ),
      ],
    );
    await tapPart(tester, 2);

    await tester.tap(otherClassification());
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('Sem narrador'), findsNothing);
    expect(find.textContaining('3:00 · '), findsOneWidget);
  });

  testWidgets('while «Dividir» saves, a tap on a part opens nothing', (
    tester,
  ) async {
    final exported = Completer<List<SplitSegmentSpec>>();
    await openPartsDividedAt1(
      tester,
      overrides: [
        authNotifierProvider.overrideWith(FakeAuthNotifier.new),
        syncNotifierProvider.overrideWith(OnlineSync.new),
        localSegmentExporterProvider.overrideWithValue((_) => exported.future),
      ],
    );
    await tapText(tester, 'Salvar 2 partes');
    await tapText(tester, 'Dividir');

    await tapPart(tester, 2);

    expect(otherClassification(), findsNothing);
    expect(find.bySemanticsLabel('Ouvir a parte 2'), findsNothing);
  });

  Future<TrimEditorNotifier> openDivide(WidgetTester tester) async {
    await openCut(tester);
    await tapText(tester, 'Dividir em partes');
    return ProviderScope.containerOf(
      tester.element(find.byType(DivideScreen)),
    ).read(trimEditorProvider(_recordingId).notifier);
  }

  double fraction(int seconds) => seconds / _total.inSeconds;

  Future<void> play(WidgetTester tester) async {
    asked.clear();
    await tester.tap(disc(Sign.play));
    await tester.pumpAndSettle();
  }

  Future<void> reach(WidgetTester tester, int seconds) async {
    position = Duration(seconds: seconds);
    positions.add(position);
    await tester.pumpAndSettle();
  }

  for (final (name, playhead, expected) in [
    ('before the start disc', 0, ['seek 10', 'play']),
    ('inside a stretch taken out', 65, ['seek 70', 'play']),
    ('after the end disc', 150, ['seek 10', 'play']),
  ]) {
    testWidgets('play on «Onde divide?» with the playhead $name starts at '
        'what stays', (tester) async {
      final editor = await openDivide(tester);
      editor
        ..confirmExcludedRange(
          startFraction: fraction(60),
          endFraction: fraction(70),
        )
        ..setStart(fraction(10))
        ..setEnd(fraction(120));
      position = Duration(seconds: playhead);

      await play(tester);

      expect(asked, expected);
    });
  }

  testWidgets('playing on «Onde divide?» goes on after a stretch taken out', (
    tester,
  ) async {
    final editor = await openDivide(tester);
    editor.confirmExcludedRange(
      startFraction: fraction(60),
      endFraction: fraction(70),
    );
    await play(tester);

    await reach(tester, 60);

    expect(asked, ['play', 'seek 70']);
  });

  testWidgets('audio already playing on «Onde divide?» stops at the end disc', (
    tester,
  ) async {
    final editor = await openDivide(tester);
    editor.setEnd(fraction(120));
    playing = true;
    asked.clear();

    await reach(tester, 120);

    expect(asked, ['pause', 'seek 120']);
  });

  testWidgets('playing on «Onde divide?» stops at the end disc', (
    tester,
  ) async {
    final editor = await openDivide(tester);
    editor.setEnd(fraction(120));
    await play(tester);

    await reach(tester, 120);

    expect(asked, ['play', 'pause', 'seek 120']);
  });

  testWidgets('behind «Sair sem salvar?», playing on «Onde divide?» still '
      'stops at the end disc', (tester) async {
    final editor = await openDivide(tester);
    editor.setEnd(fraction(120));
    await play(tester);
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();

    await reach(tester, 120);

    expect(asked, ['play', 'pause', 'seek 120']);
  });

  testWidgets('a playhead put in audio marked to leave while it plays stays '
      'there, paused', (tester) async {
    final editor = await openDivide(tester);
    editor.setEnd(fraction(120));
    await play(tester);

    tester
        .widget<DividePhoneBody>(find.byType(DividePhoneBody))
        .onSeek(fraction(150));
    await reach(tester, 150);

    expect(asked, ['play', 'pause', 'seek 150']);
  });

  testWidgets('with nothing marked, play on «Onde divide?» goes from the '
      'playhead to the end', (tester) async {
    await openDivide(tester);
    position = const Duration(seconds: 50);

    await play(tester);
    await reach(tester, _total.inSeconds);

    expect(asked, ['play']);
  });
}
