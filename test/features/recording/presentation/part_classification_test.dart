import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/recording/presentation/part_classification.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

void main() {
  final pt = lookupAppLocalizations(const Locale('pt'));
  const genres = [
    Genre(
      id: 'unclassified',
      name: 'Unclassified',
      sortOrder: 0,
      subcategories: [
        Subcategory(
          id: 'unclassified',
          genreId: 'unclassified',
          name: 'Unclassified',
        ),
      ],
    ),
    Genre(
      id: 'g1',
      name: 'Narrative',
      sortOrder: 1,
      subcategories: [
        Subcategory(id: 'unclassified', genreId: 'g1', name: 'Unclassified'),
      ],
    ),
  ];

  test(
    'a recording with neither genre nor subcategory reads «Não classificado» once',
    () {
      expect(
        describePart(pt, genres, (
          genreId: 'unclassified',
          subcategoryId: 'unclassified',
          registerId: 'casual',
        )),
        'Não classificado · Informal',
      );
    },
  );

  test('a genre with an unclassified subcategory names both', () {
    expect(
      describePart(pt, genres, (
        genreId: 'g1',
        subcategoryId: 'unclassified',
        registerId: null,
      )),
      'Narrativa · Não classificado',
    );
  });

  test('a length reads in seconds under a minute and spoken from a minute', () {
    expect(
      [
        for (final s in [53, 120, 492, 3723]) describeLength(pt, s),
      ],
      ['53 segundos', '2 minutos', '8 minutos', '1 hora e 2 minutos'],
    );
  });
}
