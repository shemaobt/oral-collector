import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/presentation/widgets/subcategory_hours.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

import '../../../../support/text_scale.dart';

final _l10n = AppLocalizationsPt();

const _genre = Genre(
  id: 'g1',
  name: 'Narrative',
  icon: 'book-open',
  subcategories: [
    Subcategory(id: 's1', genreId: 'g1', name: 'Origin / Creation Story'),
    Subcategory(id: 's2', genreId: 'g1', name: 'Parable / Illustrative Story'),
    Subcategory(id: 's3', genreId: 'g1', name: 'Legend / Hero Story'),
  ],
);

const _stat = GenreStat(
  genreId: 'g1',
  totalDurationSeconds: 7500,
  recordingCount: 19,
  subcategories: {
    's1': SubcategoryStat(
      subcategoryId: 's1',
      totalDurationSeconds: 7500,
      recordingCount: 18,
    ),
    's2': SubcategoryStat(
      subcategoryId: 's2',
      totalDurationSeconds: 2400,
      recordingCount: 1,
    ),
  },
);

Future<void> _pump(WidgetTester tester, {GenreStat? stat = _stat}) =>
    pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      child: Scaffold(
        body: SubcategoryHours(genre: _genre, stat: stat),
      ),
    );

void main() {
  testWidgets('the genre shows its name and hours', (tester) async {
    await _pump(tester);

    expect(find.text(_l10n.genre_narrative), findsOneWidget);
    expect(find.text('2 h 5 min'), findsNWidgets(2));
  });

  testWidgets('each subcategory shows its recordings and hours', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text(_l10n.sub_originStory), findsOneWidget);
    expect(find.text('18 gravações'), findsOneWidget);
    expect(find.text('1 gravação'), findsOneWidget);
    expect(find.text('40 min'), findsOneWidget);
  });

  testWidgets('a subcategory with nothing shows no recordings and no hours', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text(_l10n.projectHours_none), findsOneWidget);
    expect(find.text('0 min'), findsNothing);
  });

  testWidgets('a genre the server has not counted reads as nothing', (
    tester,
  ) async {
    await _pump(tester, stat: null);

    expect(find.text(_l10n.projectHours_none), findsNWidgets(3));
  });

  testWidgets('a row is read as one line and takes no action', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);

    final label = '${_l10n.sub_parable}, 1 gravação, 40 minutos';
    expect(find.bySemanticsLabel(label), findsOneWidget);
    final row = tester.getSemantics(find.bySemanticsLabel(label));
    expect(row.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    semantics.dispose();
  });
}
