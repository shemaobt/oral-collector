import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/core/theme/genre_colors.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/home/presentation/widgets/genres_hours_card.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_share_bar.dart';

import '../../../../support/geist.dart';
import '../../../../support/text_scale.dart';

const _genres = [
  Genre(id: 'n', name: 'Narrative', icon: 'book-open'),
  Genre(id: 'p', name: 'Poetic / Song', icon: 'music'),
  Genre(id: 'i', name: 'Instructional / Regulatory', icon: 'clipboard-list'),
  Genre(id: 'd', name: 'Oral Discourse', icon: 'message-circle'),
  Genre(id: kUnclassifiedGenreId, name: 'Unclassified'),
];

Map<String, GenreStat> _stats(Map<String, double> seconds) => {
  for (final MapEntry(:key, :value) in seconds.entries)
    key: GenreStat(
      genreId: key,
      totalDurationSeconds: value,
      recordingCount: 1,
    ),
};

Future<void> _pump(
  WidgetTester tester,
  Map<String, double> seconds, {
  List<Genre> genres = _genres,
  double scale = 1,
  Size size = kPhoneSize,
  Locale locale = const Locale('pt'),
  ThemeData? theme,
  Map<String, double> unsent = const {},
  double total = 40200,
}) => pumpAtTextScale(
  tester,
  theme: theme,
  scale: scale,
  size: size,
  locale: locale,
  child: SingleChildScrollView(
    child: GenresHoursCard(
      genres: genres,
      stats: _stats(seconds),
      unsentSeconds: unsent,
      totalSeconds: total,
    ),
  ),
);

const _project = {'n': 18600.0, 'p': 7200.0, 'i': 11400.0, 'd': 3000.0};

final _bar = find.descendant(
  of: find.byType(AppShareBar),
  matching: find.byType(DecoratedBox),
);

List<Rect> _parts(WidgetTester tester) => [
  for (var i = 0; i < _bar.evaluate().length; i++) tester.getRect(_bar.at(i)),
];

void main() {
  testWidgets('the total, one row per genre and a bar in g1 to g4 in the ratio '
      'of their hours', (tester) async {
    await _pump(tester, _project);

    expect(find.text('11 h 10 min'), findsOneWidget);
    for (final hours in ['5 h 10 min', '2 h', '3 h 10 min', '50 min']) {
      expect(find.text(hours), findsOneWidget);
    }
    expect(find.text('Não classificado'), findsNothing);
    final parts = _parts(tester);
    expect(parts.map((p) => p.height), everyElement(12));
    expect(
      [for (final p in parts) p.width * 310 / parts.first.width],
      [
        for (final r in [310, 120, 190, 50]) closeTo(r, 1e-6),
      ],
    );
    expect(
      [
        for (final b in tester.widgetList<DecoratedBox>(_bar))
          (b.decoration as BoxDecoration).color,
      ],
      [for (final t in GenreColors.light.tones) t.disc],
    );
  });

  testWidgets('a genre with nothing reads «0 min», is heard «0 minutos» and '
      'has no part in the bar', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, {'n': 18600, 'i': 11400});

    expect(find.text('0 min'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Discurso, 0 minutos'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Narrativa, 5 horas e 10 minutos'),
      findsOneWidget,
    );
    expect(
      [
        for (final b in tester.widgetList<DecoratedBox>(_bar))
          (b.decoration as BoxDecoration).color,
      ],
      [GenreColors.light.tones[0].disc, GenreColors.light.tones[2].disc],
    );
    semantics.dispose();
  });

  testWidgets('with no hours in any row the bar is one neutral part', (
    tester,
  ) async {
    await _pump(tester, {}, total: 0);

    final part = tester.widget<DecoratedBox>(_bar);
    expect((part.decoration as BoxDecoration).color, AppColors.light.border);
  });

  testWidgets('a genre with 1 min beside one with 10 h keeps a 6 px part', (
    tester,
  ) async {
    await _pump(tester, {'n': 36000, 'p': 60});

    expect(_parts(tester).last.width, closeTo(6, 1e-9));
  });

  testWidgets('hours with no genre have the last row, in the total and in the '
      'bar, in the colour of its disc', (tester) async {
    await _pump(tester, {'n': 1800, kUnclassifiedGenreId: 7200}, total: 9000);

    expect(find.text('2 h 30 min'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);
    expect(find.text('2 h'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Não classificado')).dy,
      greaterThan(tester.getTopLeft(find.text('Discurso')).dy),
    );
    final last = tester.widgetList<DecoratedBox>(_bar).last;
    expect((last.decoration as BoxDecoration).color, AppColors.light.pale);
    expect(
      tester.widget<AppDisc>(find.byType(AppDisc).last).tone,
      DiscTone.onCard,
    );
  });

  testWidgets('the hours still only on this device are in their genre\'s row '
      'and in «Não classificado»', (tester) async {
    await _pump(
      tester,
      {'n': 1800},
      unsent: {'p': 600, kUnclassifiedGenreId: 300},
      total: 2700,
    );

    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
  });

  testWidgets('a project with no genre shows no total and says so', (
    tester,
  ) async {
    await _pump(tester, {}, genres: [_genres.last]);

    expect(find.text('Este projeto ainda não tem gêneros.'), findsOneWidget);
    expect(find.text('11 h 10 min'), findsNothing);
    expect(find.byType(AppShareBar), findsNothing);
  });

  testWidgets('at 2.0 on a 390 phone nothing overflows and the hours keep '
      'their width', (tester) async {
    await _pump(tester, _project, scale: 2);

    expectNoOverflow(tester);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('50 min'))
          .didExceedMaxLines,
      isFalse,
    );
    expect(
      tester.getSize(find.text('5 h 10 min')).width,
      greaterThanOrEqualTo(200),
    );
  });

  testWidgets('each seeded genre reads its short name, capitalised, whole at '
      '360 dp', (tester) async {
    await loadGeist();
    await _pump(
      tester,
      _project,
      size: const Size(360, 640),
      theme: AppTheme.lightTheme,
    );

    for (final name in ['Narrativa', 'Poético', 'Instrucional', 'Discurso']) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(name));
      expect(paragraph.didExceedMaxLines, isFalse, reason: name);
    }
    for (final hours in ['5 h 10 min', '2 h', '3 h 10 min', '50 min']) {
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(hours))
            .didExceedMaxLines,
        isFalse,
      );
    }
    expect(find.text('Instrucional / Regulatório'), findsNothing);
  });

  testWidgets('in English the four read their English short names', (
    tester,
  ) async {
    await _pump(tester, _project, locale: const Locale('en'));

    for (final name in ['Narrative', 'Poetry', 'Instruction', 'Discourse']) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('a project-made genre keeps its own name, cut with «…» and its '
      'hours whole', (tester) async {
    const long = 'Histórias contadas pelos anciãos da aldeia ao entardecer';
    await loadGeist();
    await _pump(
      tester,
      {'x': 3000},
      theme: AppTheme.lightTheme,
      genres: const [Genre(id: 'x', name: long)],
      size: const Size(360, 640),
    );

    final name = tester.renderObject<RenderParagraph>(find.text(long));
    expect(name.didExceedMaxLines, isTrue);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('50 min'))
          .didExceedMaxLines,
      isFalse,
    );
  });
}
