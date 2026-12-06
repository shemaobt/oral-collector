import 'dart:async';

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
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/classify_recording_dialog.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_pill.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_steps.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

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

  group('one question per sheet', () {
    late AppLocalizations pt;

    setUpAll(() async {
      pt = await AppLocalizations.delegate.load(const Locale('pt'));
    });

    Future<List<ClassifyResult>> open(
      WidgetTester tester, {
      String genreId = kUnclassifiedGenreId,
      Future<RecordingMutationResult>? outcome,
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
            onPressed: () => showCompleteFichaSteps(
              context,
              recording: recording,
              storyteller: null,
              onAnswer: (answer) async {
                saved.add(answer);
                return outcome ?? RecordingMutationResult.success;
              },
            ),
            child: const Text('open'),
          ),
        ),
      );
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
        outcome: Future.value(RecordingMutationResult.savedLocallyOnly),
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
      await open(tester, outcome: Future.value(RecordingMutationResult.failed));

      await answer(tester, pt.genre_narrative);

      expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
      expect(find.text(pt.recording_updateFailed), findsOneWidget);
    });

    testWidgets('the next question waits for the answer to be saved', (
      tester,
    ) async {
      final saving = Completer<RecordingMutationResult>();
      await open(tester, outcome: saving.future);

      await answer(tester, pt.genre_narrative);
      expect(find.text(pt.saveForm_whatGenre), findsOneWidget);
      expect(find.text(pt.saveForm_whatKind('narrativa')), findsNothing);

      saving.complete(RecordingMutationResult.success);
      await tester.pumpAndSettle();
      expect(find.text(pt.saveForm_whatKind('narrativa')), findsOneWidget);
    });
  });
}
