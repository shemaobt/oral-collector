import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_state.dart';
import 'package:oral_collector/features/recording/presentation/part_classification.dart';
import 'package:oral_collector/features/recording/presentation/widgets/web_part_panel.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_tile.dart';

class _FakeGenreNotifier extends GenreNotifier {
  @override
  GenreState build() => const GenreState(genres: _genres);
}

const _genres = [
  Genre(
    id: 'g-primary',
    name: 'Folktale',
    subcategories: [
      Subcategory(id: 'sub-A', genreId: 'g-primary', name: 'Origin myth'),
      Subcategory(id: 'sub-B', genreId: 'g-primary', name: 'Trickster story'),
    ],
  ),
  Genre(
    id: 'g-secondary',
    name: 'Song',
    subcategories: [
      Subcategory(id: 'sub-S1', genreId: 'g-secondary', name: 'Lullaby'),
      Subcategory(id: 'sub-S2', genreId: 'g-secondary', name: 'Work song'),
    ],
  ),
];

Widget _choices(PartClassification part, PartClassification secondary) {
  var chosen = part;
  return ProviderScope(
    overrides: [genreNotifierProvider.overrideWith(_FakeGenreNotifier.new)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) => PartChoices(
              chosen: chosen,
              recording: part,
              secondary: secondary,
              onChosen: (next) => setState(() => chosen = next),
            ),
          ),
        ),
      ),
    ),
  );
}

PartClassification _part([String? genreId, String? sub, String? register]) =>
    (genreId: genreId, subcategoryId: sub, registerId: register);

Future<void> _tapChoice(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

class _TwoParts extends TrimEditorNotifier {
  @override
  TrimEditorState build(String arg) => TrimEditorState(
    isLoading: false,
    totalDuration: const Duration(seconds: 10),
    splitPoints: const [0.5],
    recording: LocalRecordingEntity(
      id: arg,
      projectId: 'p',
      genreId: 'g-primary',
      subcategoryId: 'sub-A',
      registerId: 'intimate',
      secondaryGenreId: 'g-primary',
      secondarySubcategoryId: 'sub-A',
      secondaryRegisterId: 'ceremonial',
      durationSeconds: 10,
      fileSizeBytes: 10,
      format: 'm4a',
      localFilePath: '/r.m4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      recordedAt: DateTime(2026, 12),
      createdAt: DateTime(2026, 12),
      retryCount: 0,
      uploadedBytes: 0,
    ),
  );
}

final _song = _part('g-secondary', 'sub-S1', 'ceremonial');

ProviderContainer _twoParts() {
  final c = ProviderContainer(
    overrides: [
      genreNotifierProvider.overrideWith(_FakeGenreNotifier.new),
      trimEditorProvider.overrideWith(_TwoParts.new),
    ],
  )..listen(trimEditorProvider('r'), (_, _) {});
  addTearDown(c.dispose);
  return c;
}

void _classify(ProviderContainer c, int index, PartClassification to) => c
    .read(trimEditorProvider('r').notifier)
    .setSegmentTaxonomy(
      index: index,
      genreId: to.genreId,
      subcategoryId: to.subcategoryId,
      registerId: to.registerId,
    );

PartClassification _partOf(ProviderContainer c, int i) =>
    c.read(trimEditorProvider('r')).part(i);

Future<void> _openPanel(
  WidgetTester tester,
  ProviderContainer c,
  int index, {
  VoidCallback? onClose,
}) async {
  await tester.binding.setSurfaceSize(const Size(600, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: WebPartPanel(
              recordingId: 'r',
              index: index,
              onClose: onClose ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('the part panel', () {
    testWidgets('«Same as part 1» is not offered on Part 1; on Part 2 it reads '
        'Part 1\'s classification and gives it to Part 2', (tester) async {
      final c = _twoParts();
      _classify(c, 0, _song);

      await _openPanel(tester, c, 0);
      expect(find.textContaining('Same as part'), findsNothing);
      expect(find.text('Same as the recording'), findsOneWidget);

      await _openPanel(tester, c, 1);
      expect(find.text('Song · Lullaby · Ceremonial'), findsOneWidget);
      await _tapChoice(tester, 'Same as part 1');

      expect(_partOf(c, 1), _song);
    });

    testWidgets('a genre, subcategory and speech ticked for all the parts '
        'reach every part on «Done», which closes the panel; the way back to '
        'the recording\'s genre, which would now equal its alternative '
        'classification, is not offered', (tester) async {
      final c = _twoParts();
      var closed = false;
      await _openPanel(tester, c, 1, onClose: () => closed = true);

      for (final choice in ['Song', 'Lullaby', 'Ceremonial']) {
        await _tapChoice(tester, choice);
      }
      expect(find.text('Folktale'), findsNothing);
      await _tapChoice(tester, 'Apply to all the parts');
      await _tapChoice(tester, 'Done');

      expect(closed, isTrue);
      expect(_partOf(c, 0), _song);
      expect(_partOf(c, 1), _song);
    });

    testWidgets('«Same as the recording» gives the part back the recording\'s '
        'classification; the back disc closes the panel', (tester) async {
      final c = _twoParts();
      _classify(c, 0, _song);
      var closed = false;
      await _openPanel(tester, c, 0, onClose: () => closed = true);

      expect(find.text('Folktale · Origin myth · Intimate'), findsOneWidget);
      await _tapChoice(tester, 'Same as the recording');
      await tester.tap(find.bySemanticsLabel('Back to the parts'));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(c.read(trimEditorProvider('r')).hasOwnClassification(0), isFalse);
      expect(_partOf(c, 0), _part('g-primary', 'sub-A', 'intimate'));
    });

    testWidgets('the back disc sits 18 inside the card and 14 before the '
        'title; the tick\'s words share the centre of «Done»', (tester) async {
      await _openPanel(tester, _twoParts(), 1);
      final disc = tester.getRect(find.byType(AppDisc));
      double centre(String text) => tester.getCenter(find.text(text)).dy;

      expect(disc.left - tester.getRect(find.byType(AppTile)).left, 18);
      expect(tester.getRect(find.text('Part 2')).left - disc.right, 14);
      expect(centre('Apply to all the parts'), closeTo(centre('Done'), 1));
    });

    testWidgets('«Apply to all the parts» is one checkable control at 15: a '
        'tap between the tick and its words marks it', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openPanel(tester, _twoParts(), 1);
      final words = find.text('Apply to all the parts');
      await tester.tapAt(tester.getRect(words).centerLeft - const Offset(6, 0));
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(words).style!.fontSize, 15);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Apply to all the parts')),
        containsSemantics(hasCheckedState: true, isChecked: true),
      );
      semantics.dispose();
    });
  });

  group('the choices that would equal the alternative classification are not '
      'offered', () {
    final shown = [
      (
        'the alternative genre, when the part already matches its subcategory '
            'and speech',
        _part('g-primary'),
        _part('g-secondary'),
        absent: 'Song',
        present: 'Folktale',
      ),
      (
        'the alternative genre stays while the part\'s subcategory differs',
        _part('g-primary', 'sub-A'),
        _part('g-secondary', 'sub-S1'),
        absent: null,
        present: 'Song',
      ),
      (
        'the alternative subcategory, when the part already matches its genre '
            'and speech',
        _part('g-primary'),
        _part('g-primary', 'sub-A'),
        absent: 'Origin myth',
        present: 'Trickster story',
      ),
      (
        'the alternative speech, when the part already matches its genre and '
            'subcategory',
        _part('g-primary'),
        _part('g-primary', null, 'ceremonial'),
        absent: 'Ceremonial',
        present: 'Intimate',
      ),
      (
        'the alternative speech stays while the part\'s genre differs',
        _part('g-primary'),
        _part('g-secondary', null, 'ceremonial'),
        absent: null,
        present: 'Ceremonial',
      ),
    ];
    for (final (name, part, secondary, :absent, :present) in shown) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_choices(part, secondary));
        await tester.pumpAndSettle();

        if (absent != null) expect(find.text(absent), findsNothing);
        expect(find.text(present), findsOneWidget);
      });
    }

    testWidgets('a speech under another subcategory withholds the alternative '
        'one, then the recording\'s genre from another', (tester) async {
      await tester.pumpWidget(
        _choices(
          _part('g-primary', 'sub-A', 'formal'),
          _part('g-primary', 'sub-A', 'ceremonial'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ceremonial'), findsNothing);
      await _tapChoice(tester, 'Trickster story');
      await _tapChoice(tester, 'Ceremonial');

      expect(find.text('Origin myth'), findsNothing);
      await _tapChoice(tester, 'Song');
      expect(find.text('Folktale'), findsNothing);
    });

    testWidgets('a part may take the alternative genre, which then withholds '
        'only the alternative subcategory', (tester) async {
      await tester.pumpWidget(
        _choices(_part('g-primary', 'sub-A'), _part('g-secondary', 'sub-S1')),
      );
      await tester.pumpAndSettle();

      await _tapChoice(tester, 'Song');

      expect(find.text('Lullaby'), findsNothing);
      expect(find.text('Work song'), findsOneWidget);
    });
  });
}
