import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/presentation/part_classification.dart';
import 'package:oral_collector/features/recording/presentation/widgets/web_part_panel.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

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

void main() {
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
