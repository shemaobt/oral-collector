import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/genre/presentation/widgets/genre_choices.dart';

import '../../../../support/text_scale.dart';

const _phone = Size(360, 640);
const _androidLargest = 2.0;

class _Genres extends GenreNotifier {
  _Genres(this._genres);

  final List<Genre> _genres;

  @override
  GenreState build() => GenreState(genres: _genres);

  @override
  Future<void> fetchGenres() async {}
}

const _four = [
  Genre(id: 'g1', name: 'Narrative'),
  Genre(id: 'g2', name: 'Poetic / Song'),
  Genre(id: 'g3', name: 'Instructional / Regulatory'),
  Genre(id: 'g4', name: 'Oral Discourse'),
];

const _unclassified = Genre(id: 'unclassified', name: 'Unclassified');

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

void main() {
  setUpAll(() async {
    final loader = FontLoader('Geist');
    for (final weight in ['Medium', 'SemiBold']) {
      final bytes = File('assets/fonts/Geist-$weight.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  Future<void> pump(
    WidgetTester tester,
    List<Genre> genres, {
    double scale = 1,
    Locale locale = const Locale('pt'),
  }) => pumpAtTextScale(
    tester,
    scale: scale,
    size: _phone,
    locale: locale,
    theme: AppTheme.lightTheme,
    overrides: [genreNotifierProvider.overrideWith(() => _Genres(genres))],
    child: const Padding(
      padding: EdgeInsets.all(20),
      child: GenreChoices(chosenId: null, onChanged: _ignore),
    ),
  );

  testWidgets('no-genre square reads whole in Portuguese', (tester) async {
    await pump(tester, [..._four, _unclassified]);

    expect(_paragraph(tester, 'Não classificado').didExceedMaxLines, isFalse);
    expectNoOverflow(tester);
  });

  testWidgets('no-genre square reads whole in English', (tester) async {
    await pump(tester, [..._four, _unclassified], locale: const Locale('en'));

    expect(_paragraph(tester, 'Unclassified').didExceedMaxLines, isFalse);
    expectNoOverflow(tester);
  });

  testWidgets('no-genre square reads whole at the largest font', (
    tester,
  ) async {
    await pump(tester, [..._four, _unclassified], scale: _androidLargest);

    expect(_paragraph(tester, 'Não classificado').didExceedMaxLines, isFalse);
    expectNoOverflow(tester);
  });

  testWidgets('the four genres keep their places', (tester) async {
    await pump(tester, [..._four, _unclassified]);
    final before = [
      for (final name in ['Narrativa', 'Poético', 'Instrucional', 'Discurso'])
        tester.getCenter(find.text(name)),
    ];

    await pump(tester, _four);

    expect([
      for (final name in ['Narrativa', 'Poético', 'Instrucional', 'Discurso'])
        tester.getCenter(find.text(name)),
    ], before);
  });

  testWidgets('a long project genre ends in an ellipsis only past two lines', (
    tester,
  ) async {
    const long = Genre(
      id: 'custom',
      name: 'Canções de ninar das avós da aldeia do rio grande',
    );
    await pump(tester, [..._four, long]);

    final paragraph = _paragraph(tester, long.name);
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(paragraph.maxLines, 2);
    expectNoOverflow(tester);
  });
}

void _ignore(String? _) {}
