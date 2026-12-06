/// The pill and the sheet that walk a user through what a recording still owes
/// (ENG-374).
///
/// Both are tested standalone rather than through RecordingDetailScreen: that
/// screen cannot be pumped in its loaded state, because the hero player takes
/// near-unbounded constraints under the test font.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/domain/entities/review_pendency.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/classify_recording_dialog.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_pill.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_sheet.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_steps.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';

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
      Genre(id: 'discourse', name: 'Oral Discourse'),
    ],
  );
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
  group('the pill', () {
    testWidgets('a complete ficha gets no pill at all', (tester) async {
      await tester.pumpWidget(
        host(CompleteFichaPill(pendencyCount: 0, onTap: () {})),
      );

      // Not "an all good badge" — nothing. A finished ficha should stop
      // occupying the screen.
      expect(find.byType(CompleteFichaPill), findsOneWidget);
      expect(find.byIcon(LucideIcons.clipboardCheck), findsNothing);
    });

    testWidgets('shows how many fields are still open', (tester) async {
      await tester.pumpWidget(
        host(CompleteFichaPill(pendencyCount: 3, onTap: () {})),
      );

      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('tapping it asks to open the guided flow', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        host(CompleteFichaPill(pendencyCount: 2, onTap: () => opened++)),
      );

      await tester.tap(find.byType(CompleteFichaPill));
      await tester.pump();

      expect(opened, 1);
    });
  });

  group('the sheet', () {
    testWidgets('lists one step per open field', (tester) async {
      await tester.pumpWidget(
        host(
          CompleteFichaSheet(
            steps: const [
              PendencyKind.classification,
              PendencyKind.description,
              PendencyKind.storyteller,
            ],
            resolved: const {},
            onStep: (_) {},
          ),
        ),
      );

      expect(find.byType(CompleteFichaStepTile), findsNWidgets(3));
    });

    testWidgets('a field the user already filled in reads as done', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          CompleteFichaSheet(
            steps: const [
              PendencyKind.classification,
              PendencyKind.storyteller,
            ],
            resolved: const {PendencyKind.classification},
            onStep: (_) {},
          ),
        ),
      );

      // The first step is ticked off, so its number gives way to a check mark;
      // the second still shows its position in the queue.
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('the subtitle counts what is still open, not the whole '
        'list', (tester) async {
      await tester.pumpWidget(
        host(
          CompleteFichaSheet(
            steps: const [
              PendencyKind.classification,
              PendencyKind.description,
              PendencyKind.storyteller,
            ],
            resolved: const {
              PendencyKind.classification,
              PendencyKind.description,
            },
            onStep: (_) {},
          ),
        ),
      );

      final en = AppLocalizationsEn();
      expect(
        find.text(en.recording_completeFichaSubtitle(1)),
        findsOneWidget,
        reason: 'two of the three steps are done, so one is still open',
      );
      expect(find.text(en.recording_completeFichaSubtitle(3)), findsNothing);
    });

    testWidgets('nothing left open means no count to report', (tester) async {
      await tester.pumpWidget(
        host(
          CompleteFichaSheet(
            steps: const [PendencyKind.classification],
            resolved: const {PendencyKind.classification},
            onStep: (_) {},
          ),
        ),
      );

      // Neither "0 fields are still open" nor a stale count of the whole list:
      // there is nothing left to report, so the line goes away.
      final en = AppLocalizationsEn();
      expect(find.text(en.recording_completeFichaSubtitle(0)), findsNothing);
      expect(find.text(en.recording_completeFichaSubtitle(1)), findsNothing);
      expect(find.text(en.recording_completeFichaTitle), findsOneWidget);
    });

    testWidgets('a step stays listed after it is done, so progress is '
        'visible', (tester) async {
      await tester.pumpWidget(
        host(
          CompleteFichaSheet(
            steps: const [PendencyKind.classification],
            resolved: const {PendencyKind.classification},
            onStep: (_) {},
          ),
        ),
      );

      // The step is not removed when it resolves — a row vanishing under the
      // user's finger is how you lose your place in a list.
      expect(find.byType(CompleteFichaStepTile), findsOneWidget);
    });

    testWidgets('tapping a step opens that field, not another', (tester) async {
      final opened = <PendencyKind>[];
      await tester.pumpWidget(
        host(
          CompleteFichaSheet(
            steps: const [
              PendencyKind.classification,
              PendencyKind.storyteller,
            ],
            resolved: const {},
            onStep: opened.add,
          ),
        ),
      );

      await tester.tap(
        find.byWidgetPredicate(
          (w) =>
              w is CompleteFichaStepTile && w.kind == PendencyKind.storyteller,
        ),
      );
      await tester.pump();

      expect(opened, [PendencyKind.storyteller]);
    });

    testWidgets('the primary action goes to the first unfinished step', (
      tester,
    ) async {
      final opened = <PendencyKind>[];
      await tester.pumpWidget(
        host(
          CompleteFichaSheet(
            steps: const [
              PendencyKind.classification,
              PendencyKind.description,
              PendencyKind.storyteller,
            ],
            resolved: const {PendencyKind.classification},
            onStep: opened.add,
          ),
        ),
      );

      await tester.tap(find.byKey(CompleteFichaSheet.ctaKey));
      await tester.pump();

      expect(opened, [PendencyKind.description]);
    });
  });

  group('one question per sheet', () {
    late AppLocalizations pt;

    setUpAll(() async {
      pt = await AppLocalizations.delegate.load(const Locale('pt'));
    });

    Future<List<ClassifyResult>> open(
      WidgetTester tester, {
      String genreId = kUnclassifiedGenreId,
      String? registerId,
      Future<RecordingMutationResult> Function()? respond,
    }) async {
      final saved = <ClassifyResult>[];
      final recording = LocalRecordingEntity(
        id: 'rec-1',
        projectId: 'p1',
        genreId: genreId,
        title: 'O rio',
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
        registerId: registerId,
        serverId: registerId == null ? null : 'srv-1',
        reviewFlags: [
          if (registerId != null)
            const ReviewFlag(code: 'missing_classification', origin: 'server'),
        ],
      );
      await pumpAtTextScale(
        tester,
        locale: const Locale('pt'),
        theme: AppTheme.lightTheme,
        overrides: [
          genreNotifierProvider.overrideWith(_Genres.new),
          audioPlayerFactoryProvider.overrideWithValue(_player),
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

      await answer(tester, pt.genre_narrative);
      expect(find.text(pt.saveForm_whatKind('narrativa')), findsOneWidget);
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

    testWidgets('a genre and no register: only the way of speaking', (
      tester,
    ) async {
      final saved = await open(tester, genreId: 'narrative');
      expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);
      expect(dots(1, 1), findsOneWidget);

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

    testWidgets('a genre with no subcategory skips that step and counts one '
        'dot fewer', (tester) async {
      await open(tester);

      await answer(tester, pt.genre_oralDiscourse);

      expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);
      expect(dots(2, 2), findsOneWidget);
    });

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

    testWidgets('an answer that was not saved does not move on', (
      tester,
    ) async {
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
      expect(find.text(pt.saveForm_whatKind('narrativa')), findsNothing);

      saving.complete(RecordingMutationResult.success);
      await tester.pumpAndSettle();
      expect(find.text(pt.saveForm_whatKind('narrativa')), findsOneWidget);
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

    testWidgets('back while an answer saves stays on the previous question', (
      tester,
    ) async {
      var calls = 0;
      final saving = Completer<RecordingMutationResult>();
      await open(
        tester,
        respond: () => calls++ == 0
            ? Future.value(RecordingMutationResult.success)
            : saving.future,
      );
      await answer(tester, pt.genre_narrative);

      await tester.tap(find.text(pt.sub_originStory));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Voltar'));
      saving.complete(RecordingMutationResult.success);
      await tester.pumpAndSettle();

      expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
      expect(find.text(pt.saveForm_howWasSpeech), findsNothing);

      await answer(tester, pt.genre_narrative);
      expectChosen(tester, pt.sub_originStory);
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

      expect(find.text(pt.saveForm_whatKind('narrativa')), findsOneWidget);
      expectChosen(tester, pt.sub_originStory);

      await tester.tap(find.bySemanticsLabel('Voltar').last);
      await tester.pumpAndSettle();
      await answer(tester, pt.genre_narrative);

      expect(saved.last.subcategoryId, 'origin');
    });
  });
}
