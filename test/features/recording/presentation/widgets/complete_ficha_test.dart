import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/core/theme/tokens.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/register.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_steps.dart';
import 'package:oral_collector/features/recording/presentation/widgets/ficha_step_frame.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_controls.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_filter_choice.dart';
import 'package:oral_collector/shared/widgets/big_choice.dart';

import '../../../../support/text_scale.dart';

class _MockPlayer extends Mock implements AudioPlayer {}

AudioPlayer _player() {
  final player = _MockPlayer();
  when(() => player.dispose()).thenAnswer((_) async {});
  when(
    () => player.playerStateStream,
  ).thenAnswer((_) => Stream.value(PlayerState(false, ProcessingState.ready)));
  return player;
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
          Subcategory(id: 's-dirge', genreId: 'poetic', name: 'Funeral Dirge'),
        ],
      ),
      Genre(id: 'discourse', name: 'Oral Discourse'),
    ],
  );
}

Storyteller _person(String id, String name, {String projectId = 'p1'}) =>
    Storyteller(
      id: id,
      projectId: projectId,
      name: name,
      sex: StorytellerSex.female,
      externalAcceptanceConfirmed: true,
      createdAt: DateTime(2026),
    );

final _iraci = _person('st-iraci', 'Dona Iraci');
final _joaquim = _person('st-joaquim', 'Seu Joaquim');
final _elsewhere = _person('st-else', 'Dona Zefa', projectId: 'p2');

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: 'p1',
    storytellers: [_iraci, _joaquim],
  );

  @override
  Future<void> fetch(String projectId) async {}
}

class _Sync extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
}

Widget host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void expectChosen(WidgetTester tester, String label, {bool chosen = true}) =>
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^$label'))),
      isSemantics(isSelected: chosen),
    );

void main() {
  group('one question per sheet', () => _steps(wide: false));
  group('one question per window', () => _steps(wide: true));
}

void _steps({required bool wide}) {
  late AppLocalizations pt;

  setUpAll(() async {
    pt = await AppLocalizations.delegate.load(const Locale('pt'));
  });

  Future<List<ClassifyResult>> open(
    WidgetTester tester, {
    String genreId = kUnclassifiedGenreId,
    String? subcategoryId,
    String? registerId,
    bool askAll = false,
    bool complete = false,
    String? secondaryGenreId,
    String? secondarySubcategoryId,
    String? secondaryRegisterId,
    Future<RecordingMutationResult> Function()? respond,
    String? storytellerId = 'st-0',
    List<Storyteller>? told,
    bool saveAtTheEnd = false,
    String description = 'Seu Joaquim lembra a mudança da aldeia.',
    List<String>? written,
    String title = 'O rio',
    List<String> others = const [],
    List<bool>? used,
  }) async {
    final saved = <ClassifyResult>[];
    final recording = LocalRecordingEntity(
      id: 'rec-1',
      projectId: 'p1',
      genreId: genreId,
      title: title,
      durationSeconds: 760,
      fileSizeBytes: 1000,
      format: 'm4a',
      localFilePath: '',
      uploadStatus: 'local',
      cleaningStatus: 'none',
      recordedAt: DateTime(2026, 11, 3),
      createdAt: DateTime(2026, 11, 3),
      retryCount: 0,
      uploadedBytes: 0,
      subcategoryId: subcategoryId,
      registerId: registerId,
      storytellerId: storytellerId,
      description: description,
      secondaryGenreId: secondaryGenreId,
      secondarySubcategoryId: secondarySubcategoryId,
      secondaryRegisterId: secondaryRegisterId,
      serverId: registerId == null ? null : 'srv-1',
      reviewFlags: [
        if (registerId != null && !complete)
          const ReviewFlag(code: 'missing_classification', origin: 'server'),
        if (registerId != null && storytellerId == null)
          const ReviewFlag(code: 'missing_storyteller', origin: 'server'),
        if (registerId != null && description.isEmpty)
          const ReviewFlag(code: 'insufficient_description', origin: 'server'),
      ],
    );
    await pumpAtTextScale(
      tester,
      size: wide ? const Size(1280, 800) : kPhoneSize,
      locale: const Locale('pt'),
      theme: AppTheme.lightTheme,
      overrides: [
        genreNotifierProvider.overrideWith(_Genres.new),
        audioPlayerFactoryProvider.overrideWithValue(_player),
        projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
        syncNotifierProvider.overrideWith(_Sync.new),
        recentStorytellersProvider.overrideWith(
          (_) async => [_iraci, _elsewhere],
        ),
      ],
      child: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (page) => TextButton(
                onPressed: () => showCompleteFichaSteps(
                  page,
                  recording: recording,
                  storyteller: null,
                  asks: saveAtTheEnd
                      ? FichaAsks.allSavedTogether
                      : askAll
                      ? FichaAsks.all
                      : FichaAsks.missing,
                  others: others.isEmpty
                      ? null
                      : (names: others, use: () => used?.add(true)),
                  onStoryteller: (storyteller) {
                    told?.add(storyteller);
                    return respond?.call() ??
                        Future.value(RecordingMutationResult.success);
                  },
                  onDescription: (text) {
                    written?.add(text);
                    return respond?.call() ??
                        Future.value(RecordingMutationResult.success);
                  },
                  onAnswer: (answer) {
                    saved.add(answer);
                    return respond?.call() ??
                        Future.value(RecordingMutationResult.success);
                  },
                ),
                child: const Text('open'),
              ),
            ),
          ),
          child: const Text('page'),
        ),
      ),
    );
    await tester.tap(find.text('page'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return saved;
  }

  Future<void> answer(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Finder dots(int step, int total) =>
      find.bySemanticsLabel(pt.saveForm_stepOf(step, total));

  testWidgets('no genre and no register: genre, its subcategory, then the '
      'way of speaking, each answer saved with the ones before', (
    tester,
  ) async {
    final saved = await open(tester);
    expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
    expect(dots(1, 3), findsOneWidget);
    expect(find.bySemanticsLabel('Voltar'), findsNothing);
    expect(
      find.text(pt.recording_fichaOf('O rio')),
      wide ? findsOneWidget : findsNothing,
    );
    expect(find.byType(PlayPauseDisc), wide ? findsNothing : findsOneWidget);

    await answer(tester, pt.genre_narrative);
    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsOneWidget);
    expect(dots(2, 3), findsOneWidget);

    await answer(tester, pt.sub_originStory);
    expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);
    expect(dots(3, 3), findsOneWidget);

    await answer(tester, pt.register_casual);
    expect(
      [for (final s in saved) (s.genreId, s.subcategoryId, s.registerId)],
      [
        ('narrative', null, null),
        ('narrative', 'origin', null),
        ('narrative', 'origin', 'casual'),
      ],
    );
    expect(find.bySemanticsLabel(pt.common_close), findsNothing);
  });

  for (final title in [if (wide) 'Festa.', if (wide) 'Quem contou?']) {
    testWidgets('«$title» takes no second stop', (tester) async {
      await open(tester, title: title);
      expect(find.text(title), findsOneWidget);
    });
  }

  testWidgets('a genre and no register: only the way of speaking', (
    tester,
  ) async {
    final saved = await open(tester, genreId: 'narrative');
    expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);
    if (wide) {
      double middle(Finder f) => tester.getCenter(f).dy;
      final close = middle(find.bySemanticsLabel(pt.common_close));
      expect(middle(find.text(pt.saveForm_howWasSpeech)), close);
    }
    expect(dots(1, 1), wide ? findsNothing : findsOneWidget);
    expect(
      find.text(pt.recording_fichaOnlyThisLeft('O rio')),
      wide ? findsOneWidget : findsNothing,
    );
    expect(
      find.byType(AppFilterChoice),
      wide ? findsNWidgets(kRegisters.length) : findsNothing,
    );

    await answer(tester, pt.register_casual);

    expect(
      [for (final s in saved) (s.genreId, s.registerId)],
      [('narrative', 'casual')],
    );
    expect(find.bySemanticsLabel(pt.common_close), findsNothing);
  });

  testWidgets('an answer kept on the device while offline also moves on', (
    tester,
  ) async {
    await open(
      tester,
      genreId: 'narrative',
      respond: () => Future.value(RecordingMutationResult.savedLocallyOnly),
    );

    await answer(tester, pt.register_casual);

    expect(find.bySemanticsLabel(pt.common_close), findsNothing);
  });

  testWidgets('kept to the end, only the last question hides the answer '
      'that would equal the second classification', (tester) async {
    final saved = await open(
      tester,
      genreId: 'narrative',
      subcategoryId: 'origin',
      registerId: 'ceremonial',
      askAll: true,
      complete: true,
      secondaryGenreId: 'poetic',
      secondarySubcategoryId: 's-lament',
      secondaryRegisterId: 'ceremonial',
      saveAtTheEnd: true,
    );
    await answer(tester, 'Poético');
    expect(find.text(pt.sub_lament), findsOneWidget);

    await answer(tester, pt.sub_lament);
    expect(find.text(pt.register_ceremonial), findsNothing);
    await answer(tester, pt.register_formal);

    expect(
      [for (final s in saved) (s.genreId, s.subcategoryId, s.registerId)],
      [('poetic', 's-lament', 'formal')],
    );
  });

  testWidgets('kept to the end, the answers are saved once, together, with '
      'the last one', (tester) async {
    final saved = await open(tester, saveAtTheEnd: true);
    await answer(tester, pt.genre_narrative);
    await answer(tester, pt.sub_originStory);
    expect(saved, isEmpty);

    await answer(tester, pt.register_ceremonial);

    expect(
      [for (final s in saved) (s.genreId, s.subcategoryId, s.registerId)],
      [('narrative', 'origin', 'ceremonial')],
    );
  });

  testWidgets('kept to the end and closed before the last answer, nothing '
      'is saved', (tester) async {
    final saved = await open(tester, saveAtTheEnd: true);
    await answer(tester, pt.genre_narrative);

    await tester.tap(find.bySemanticsLabel(pt.common_close));
    await tester.pumpAndSettle();

    expect(saved, isEmpty);
  });

  testWidgets('a genre with no subcategory skips that step and counts one '
      'dot fewer', (tester) async {
    await open(tester);

    await answer(tester, 'Discurso');

    expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);
    expect(dots(2, 2), findsOneWidget);
  });

  testWidgets('the sheet is as tall as its step', (tester) async {
    await open(tester);

    final frame = tester.getRect(find.byType(FichaStepFrame));
    final answers = tester.getRect(find.byType(BigChoiceRow));
    expect(frame.bottom - answers.bottom, wide ? 0 : 28);
  });

  testWidgets('only the question and its answers slide; the frame stays', (
    tester,
  ) async {
    await open(tester);
    Offset close() =>
        tester.getTopLeft(find.bySemanticsLabel(pt.common_close)) -
        tester.getTopLeft(find.byType(FichaStepFrame));
    final resting = close();

    await tester.tap(find.text(pt.genre_narrative));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(FichaStepFrame), findsOneWidget);
    expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsOneWidget);
    expect(close(), resting);
  });

  testWidgets('answers line up with the question', (tester) async {
    await open(tester, genreId: 'narrative');

    final question = find.text(pt.saveForm_howWasSpeech);
    final answer = wide
        ? find.byType(AppFilterChoice).first
        : find.text(pt.register_casual);
    expect(tester.getTopLeft(answer).dx, tester.getTopLeft(question).dx);
    if (wide) {
      final second = find.byType(AppFilterChoice).at(1);
      expect(tester.getTopLeft(second).dx - tester.getTopRight(answer).dx, 10);
      expect(tester.widget<Text>(question).style?.fontSize, 30);
    }
  });

  testWidgets('a tap where the leaving step was does nothing', (tester) async {
    final saved = await open(tester);
    final discourse = tester.getCenter(find.text('Discurso'));

    await tester.tap(find.text(pt.genre_narrative));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(discourse);
    await tester.pumpAndSettle();

    expect(saved.map((s) => s.genreId), ['narrative']);
    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsOneWidget);
  });

  testWidgets('back takes no tap while a step slides', (tester) async {
    await open(tester);

    await tester.tap(find.text(pt.genre_narrative));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.bySemanticsLabel('Voltar'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsOneWidget);
    expect(dots(2, 3), findsOneWidget);
  });

  testWidgets('the leaving step goes back and the next comes from ahead', (
    tester,
  ) async {
    await open(tester);
    final edge = tester.getTopLeft(find.text(pt.saveForm_whatGenre)).dx;

    await tester.tap(find.text(pt.genre_narrative));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      tester.getTopLeft(find.text(pt.saveForm_whatGenre)).dx,
      lessThan(edge),
    );
    expect(
      tester.getTopLeft(find.text(pt.saveForm_subcategoryOf('Narrativa'))).dx,
      greaterThan(edge),
    );
  });

  testWidgets('with less motion, a step changes at once and cleanly', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester);

    await tester.tap(find.text(pt.genre_narrative));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(pt.saveForm_whatGenre), findsNothing);
    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsOneWidget);
  });

  testWidgets(
    'the squares and the subcategory title use the genre short name',
    (tester) async {
      await open(tester);
      expect(
        [
          for (final c in tester.widgetList<BigChoice>(find.byType(BigChoice)))
            c.label,
        ],
        ['Narrativa', 'Poético', 'Discurso'],
      );

      await answer(tester, 'Poético');

      expect(find.text(pt.saveForm_subcategoryOf('Poético')), findsOneWidget);
    },
  );

  testWidgets('back shows the previous question with its answer chosen', (
    tester,
  ) async {
    await open(tester);
    await answer(tester, pt.genre_narrative);

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel(pt.genre_narrative)),
      isSemantics(isSelected: true),
    );
  });

  testWidgets('an answer that was not saved does not move on', (tester) async {
    await open(
      tester,
      respond: () => Future.value(RecordingMutationResult.failed),
    );

    await answer(tester, pt.genre_narrative);

    expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
    expect(find.text(pt.recording_updateFailed), findsOneWidget);
  });

  testWidgets('the next question waits for the answer to be saved', (
    tester,
  ) async {
    final saving = Completer<RecordingMutationResult>();
    await open(tester, respond: () => saving.future);

    await answer(tester, pt.genre_narrative);
    expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsNothing);

    saving.complete(RecordingMutationResult.success);
    await tester.pumpAndSettle();
    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsOneWidget);
  });

  testWidgets('closing while the last answer saves leaves the page open', (
    tester,
  ) async {
    final saving = Completer<RecordingMutationResult>();
    await open(tester, genreId: 'narrative', respond: () => saving.future);

    await tester.tap(find.text(pt.register_casual));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(pt.common_close));
    saving.complete(RecordingMutationResult.success);
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('while an answer saves, the answers and back are dimmed and '
      'take no tap', (tester) async {
    var calls = 0;
    final saving = Completer<RecordingMutationResult>();
    final saved = await open(
      tester,
      respond: () => calls++ == 0
          ? Future.value(RecordingMutationResult.success)
          : saving.future,
    );
    await answer(tester, 'Poético');

    await tester.tap(find.text(pt.sub_lament));
    await tester.pump();
    expect(
      find.ancestor(
        of: find.text(pt.sub_lament),
        matching: find.byWidgetPredicate(
          (w) => w is Opacity && w.opacity == OpacityScale.o40,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text(pt.sub_funeralDirge), warnIfMissed: false);
    await tester.tap(find.bySemanticsLabel('Voltar'), warnIfMissed: false);
    await tester.pump();
    saving.complete(RecordingMutationResult.success);
    await tester.pumpAndSettle();

    expect(saved.map((s) => s.subcategoryId), [null, 's-lament']);
    expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Voltar').last);
    await tester.pumpAndSettle();
    expectChosen(tester, pt.sub_lament);
  });

  testWidgets('a save that throws still lets the next tap save', (
    tester,
  ) async {
    var calls = 0;
    final saved = await open(
      tester,
      genreId: 'narrative',
      respond: () => calls++ == 0
          ? Future.error(const SocketException('down'))
          : Future.value(RecordingMutationResult.success),
    );

    Object? thrown;
    await runZonedGuarded(
      () => answer(tester, pt.register_casual),
      (error, _) => thrown = error,
    );
    expect(thrown, isA<SocketException>());
    await answer(tester, pt.register_casual);

    expect(saved, hasLength(2));
    expect(find.bySemanticsLabel(pt.common_close), findsNothing);
  });

  testWidgets('answers already given read as chosen, also after back, and '
      'the same genre again keeps its kind', (tester) async {
    final saved = await open(
      tester,
      genreId: 'narrative',
      registerId: 'casual',
    );
    await answer(tester, pt.genre_narrative);
    await answer(tester, pt.sub_originStory);

    expectChosen(tester, pt.register_casual);
    expectChosen(tester, pt.register_formal, chosen: false);

    await tester.tap(find.bySemanticsLabel('Voltar').last);
    await tester.pumpAndSettle();

    expect(find.text(pt.saveForm_subcategoryOf('Narrativa')), findsOneWidget);
    expectChosen(tester, pt.sub_originStory);

    await tester.tap(find.bySemanticsLabel('Voltar').last);
    await tester.pumpAndSettle();
    await answer(tester, pt.genre_narrative);

    expect(saved.last.subcategoryId, 'origin');
  });

  group('who told it', () {
    testWidgets('a slow save takes no second pick, not even through '
        '«Outro»', (tester) async {
      final saving = Completer<RecordingMutationResult>();
      final told = <Storyteller>[];
      await open(
        tester,
        genreId: 'narrative',
        registerId: 'casual',
        complete: true,
        storytellerId: null,
        told: told,
        respond: () => saving.future,
      );
      await answer(tester, 'Dona Iraci');

      await tester.tap(
        find.bySemanticsLabel(pt.saveForm_otherPerson),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(find.text('Seu Joaquim'), findsNothing);
      saving.complete(RecordingMutationResult.success);
      await tester.pumpAndSettle();
      expect(told.map((s) => s.id), ['st-iraci']);
    });

    testWidgets('is asked after the classification, and the tap saves it', (
      tester,
    ) async {
      final told = <Storyteller>[];
      await open(tester, genreId: 'narrative', storytellerId: null, told: told);
      expect(dots(1, 2), findsOneWidget);

      await answer(tester, pt.register_casual);
      expect(find.text(pt.saveForm_whoTold), findsOneWidget);
      expect(dots(2, 2), findsOneWidget);
      await answer(tester, 'Dona Iraci');

      expect(told.map((s) => s.id), ['st-iraci']);
      expect(find.bySemanticsLabel(pt.common_close), findsNothing);
    });

    testWidgets('is the only step when only it is missing, and «Outro» '
        'picks from the whole list', (tester) async {
      final told = <Storyteller>[];
      await open(
        tester,
        genreId: 'narrative',
        registerId: 'casual',
        complete: true,
        storytellerId: null,
        told: told,
        title: '',
      );
      expect(dots(1, 1), wide ? findsNothing : findsOneWidget);
      expect(
        find.text(
          pt.recording_fichaOnlyThisLeft(
            '3 nov, 00:00 · ${pt.recordings_noStoryteller}',
          ),
        ),
        wide ? findsOneWidget : findsNothing,
      );
      expect(find.text('Dona Zefa'), findsNothing);
      await tester.tap(find.bySemanticsLabel(pt.saveForm_otherPerson));
      await tester.pumpAndSettle();
      await answer(tester, 'Seu Joaquim');

      expect(told.map((s) => s.id), ['st-joaquim']);
      expect(find.bySemanticsLabel(pt.common_close), findsNothing);
    });

    testWidgets('stays when the person may not change it', (tester) async {
      await open(
        tester,
        genreId: 'narrative',
        registerId: 'casual',
        complete: true,
        storytellerId: null,
        respond: () => Future.value(RecordingMutationResult.forbidden),
      );
      await answer(tester, 'Dona Iraci');
      expect(find.text(pt.saveForm_whoTold), findsOneWidget);
      expect(find.text(pt.recording_updateNoPermission), findsOneWidget);
    });
  });

  group('what it is about', () {
    const about = 'O rio subiu e levou a ponte.';

    Future<List<String>> openLast(
      WidgetTester tester, {
      Future<RecordingMutationResult> Function()? respond,
    }) async {
      final written = <String>[];
      await open(
        tester,
        genreId: 'narrative',
        registerId: 'casual',
        complete: true,
        storytellerId: null,
        description: '',
        written: written,
        respond: respond,
      );
      await answer(tester, 'Dona Iraci');
      return written;
    }

    testWidgets('comes last, under the name just chosen, and «Salvar» '
        'saves it and closes', (tester) async {
      final written = await openLast(tester);
      expect(find.text(pt.saveForm_whatAboutRecording), findsOneWidget);
      expect(dots(2, 2), findsOneWidget);
      expect(
        wide
            ? find.text(pt.recording_fichaOf('O rio · Dona Iraci'))
            : find.textContaining('Dona Iraci · '),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), '  $about ');
      await answer(tester, pt.common_save);

      expect(written, [about]);
      expect(find.bySemanticsLabel(pt.common_close), findsNothing);
    });

    testWidgets('a description too short is told so and not saved', (
      tester,
    ) async {
      final written = await openLast(tester);

      await tester.enterText(find.byType(TextField), 'O rio.');
      await answer(tester, pt.common_save);

      expect(find.text(pt.recording_descriptionTooShortToSend), findsOneWidget);
      expect(written, isEmpty);
    });

    testWidgets('«Depois» closes and saves no description', (tester) async {
      final written = await openLast(tester);

      await tester.enterText(find.byType(TextField), about);
      await answer(tester, pt.saveForm_later);

      expect(written, isEmpty);
      expect(find.bySemanticsLabel(pt.common_close), findsNothing);
    });

    testWidgets('a slow «Salvar» takes no correction and no second tap', (
      tester,
    ) async {
      var calls = 0;
      final saving = Completer<RecordingMutationResult>();
      final written = await openLast(
        tester,
        respond: () => calls++ == 0
            ? Future.value(RecordingMutationResult.success)
            : saving.future,
      );
      await tester.enterText(find.byType(TextField), about);
      await answer(tester, pt.common_save);

      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(find.text(pt.common_save), warnIfMissed: false);
      saving.complete(RecordingMutationResult.success);
      await tester.pumpAndSettle();

      expect(written, [about]);
    });

    testWidgets('keeps the text when it was not saved', (tester) async {
      var calls = 0;
      await openLast(
        tester,
        respond: () => Future.value(
          calls++ == 0
              ? RecordingMutationResult.success
              : RecordingMutationResult.failed,
        ),
      );

      await tester.enterText(find.byType(TextField), about);
      await answer(tester, pt.common_save);

      expect(find.text(about), findsOneWidget);
      expect(find.text(pt.recording_updateFailed), findsOneWidget);
    });

    testWidgets('the keyboard does not cover «Salvar»', (tester) async {
      await openLast(tester);

      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      final keyboardTop =
          (tester.view.physicalSize.height - 900) /
          tester.view.devicePixelRatio;
      expect(
        tester.getRect(find.text(pt.common_save)).bottom,
        lessThanOrEqualTo(keyboardTop),
      );
    });

    testWidgets('on a small phone the field stays above the keyboard', (
      tester,
    ) async {
      await openLast(tester);
      final ratio = tester.view.devicePixelRatio;
      tester.view.physicalSize = const Size(360, 640) * ratio;
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = FakeViewPadding(bottom: 300 * ratio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      final field = tester.getRect(find.byType(TextField));
      final shown = tester.getRect(find.byType(SingleChildScrollView).first);
      expect(field.top, greaterThanOrEqualTo(shown.top));
      expect(field.bottom, lessThanOrEqualTo(640 - 300));
    }, skip: wide);
  });

  group('imported with others', () {
    const others = ['relato-aldeia', 'canto-roca'];
    Finder row() =>
        find.bySemanticsLabel(RegExp('^${pt.recording_useFichaForOthers(2)}'));

    testWidgets('the last step ends with the switch, on, named for the '
        'others, and leaving by an answer uses the ficha for them', (
      tester,
    ) async {
      final used = <bool>[];
      await open(tester, genreId: 'narrative', others: others, used: used);

      expect(find.text('relato-aldeia e canto-roca'), findsOneWidget);
      expect(
        tester.getSemantics(row()),
        isSemantics(hasToggledState: true, isToggled: true),
      );

      await answer(tester, pt.register_casual);
      expect(used, [true]);
    });

    testWidgets('switched off, leaving the last step uses it for no one', (
      tester,
    ) async {
      final used = <bool>[];
      await open(tester, genreId: 'narrative', others: others, used: used);

      await tester.tap(row());
      await tester.pump();
      expect(tester.getSemantics(row()), isSemantics(isToggled: false));
      await answer(tester, pt.register_casual);

      expect(used, isEmpty);
    });

    for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
      (
        'the close disc',
        (tester) => tester.tap(find.bySemanticsLabel(pt.common_close).last),
      ),
      ('the system back', (tester) => tester.binding.handlePopRoute()),
    ]) {
      testWidgets('closing the last step by $way uses it for no one', (
        tester,
      ) async {
        final used = <bool>[];
        await open(tester, genreId: 'narrative', others: others, used: used);
        expect(row(), findsOneWidget);

        await close(tester);
        await tester.pumpAndSettle();

        expect(find.text(pt.saveForm_howWasSpeech), findsNothing);
        expect(used, isEmpty);
      });
    }

    testWidgets('a genre with no kind, answered where the switch was not '
        'shown, uses it for no one', (tester) async {
      final used = <bool>[];
      await open(tester, registerId: 'casual', others: others, used: used);
      expect(row(), findsNothing);

      await answer(tester, 'Discurso');

      expect(find.text(pt.saveForm_whatGenre), findsNothing);
      expect(used, isEmpty);
    });

    testWidgets('a step before the last shows no switch, and closing there '
        'uses it for no one', (tester) async {
      final used = <bool>[];
      await open(tester, others: others, used: used);
      expect(row(), findsNothing);

      await tester.tap(find.bySemanticsLabel(pt.common_close).last);
      await tester.pumpAndSettle();

      expect(used, isEmpty);
    });
  });

  group('classificar', () {
    testWidgets('a classified recording is asked all three steps, each with '
        'its answer chosen', (tester) async {
      final saved = await open(
        tester,
        genreId: 'narrative',
        subcategoryId: 'origin',
        registerId: 'casual',
        askAll: true,
        complete: true,
        storytellerId: null,
      );
      expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
      expect(dots(1, 3), findsOneWidget);
      expectChosen(tester, pt.genre_narrative);

      await answer(tester, pt.genre_narrative);
      expectChosen(tester, pt.sub_originStory);

      await answer(tester, pt.sub_originStory);
      expect(dots(3, 3), findsOneWidget);
      expectChosen(tester, pt.register_casual);

      await answer(tester, pt.register_formal);
      expect(
        (saved.last.genreId, saved.last.subcategoryId, saved.last.registerId),
        ('narrative', 'origin', 'formal'),
      );
      expect(find.bySemanticsLabel(pt.common_close), findsNothing);
    });

    testWidgets('a genre with no subcategory asks two steps', (tester) async {
      await open(
        tester,
        genreId: 'narrative',
        registerId: 'casual',
        askAll: true,
        complete: true,
      );

      await answer(tester, 'Discurso');

      expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);
      expect(dots(2, 2), findsOneWidget);
    });

    testWidgets('no genre is offered that would make the classification '
        'equal to the second one', (tester) async {
      await open(
        tester,
        genreId: 'narrative',
        subcategoryId: 'origin',
        registerId: 'casual',
        askAll: true,
        complete: true,
        secondaryGenreId: 'discourse',
        secondaryRegisterId: 'casual',
      );

      expect(find.text('Discurso'), findsNothing);
      expect(find.text('Poético'), findsOneWidget);
    });

    testWidgets('the kind that would equal the second classification is not '
        'offered', (tester) async {
      await open(
        tester,
        genreId: 'narrative',
        subcategoryId: 'origin',
        registerId: 'casual',
        askAll: true,
        complete: true,
        secondaryGenreId: 'poetic',
        secondarySubcategoryId: 's-lament',
        secondaryRegisterId: 'casual',
      );

      await answer(tester, 'Poético');

      expect(find.text(pt.saveForm_subcategoryOf('Poético')), findsOneWidget);
      expect(find.text(pt.sub_lament), findsNothing);
    });

    testWidgets('the way that would equal the second classification is not '
        'offered, so the run ends saved whole', (tester) async {
      final saved = await open(
        tester,
        genreId: 'narrative',
        subcategoryId: 'origin',
        registerId: 'casual',
        askAll: true,
        complete: true,
        secondaryGenreId: 'poetic',
        secondarySubcategoryId: 's-lament',
        secondaryRegisterId: 'formal',
      );

      await answer(tester, 'Poético');
      await answer(tester, pt.sub_lament);
      expect(find.text(pt.register_formal), findsNothing);
      await answer(tester, pt.register_consultative);

      expect(
        (saved.last.genreId, saved.last.subcategoryId, saved.last.registerId),
        ('poetic', 's-lament', 'consultative'),
      );
      expect(find.bySemanticsLabel(pt.common_close), findsNothing);
    });
  });
}
