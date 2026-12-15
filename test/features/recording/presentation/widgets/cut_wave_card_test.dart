import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/recording/presentation/exclude_range_draft.dart';
import 'package:oral_collector/features/recording/presentation/excluded_range.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';

import '../../../../support/text_scale.dart';

void main() {
  final bars = List<double>.filled(2000, 0.5);
  late List<double> starts;
  late List<double> ends;
  late List<ExcludeRangeDraft> marks;

  double at(num seconds) => seconds / 192;

  Future<List<double>> pumpCard(
    WidgetTester tester, {
    double playhead = 0,
    double start = 0,
    double end = 1,
    Locale locale = const Locale('en'),
    double scale = 1.0,
    Size size = kPhoneSize,
    ExcludeRangeDraft? marking,
    List<ExcludedRange> takenOut = const [],
    List<WavePart> parts = const [],
    double sideGestures = 0,
  }) async {
    final seeks = <double>[];
    starts = [];
    ends = [];
    marks = [];
    await pumpAtTextScale(
      tester,
      theme: AppTheme.lightTheme,
      locale: locale,
      scale: scale,
      size: size,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            systemGestureInsets: EdgeInsets.symmetric(horizontal: sideGestures),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CutWaveCard(
              bars: bars,
              playheadFraction: playhead,
              onSeek: seeks.add,
              total: const Duration(seconds: 192),
              start: start,
              end: end,
              kept: const Duration(seconds: 192),
              onStartChanged: starts.add,
              onEndChanged: ends.add,
              marking: marking,
              markedLength: const Duration(seconds: 22),
              onMarkingChanged: marks.add,
              takenOut: takenOut,
              parts: parts,
            ),
          ),
        ),
      ),
    );
    return seeks;
  }

  ScrollPosition scrollPosition(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position;

  group('the two discs of a stretch', () {
    double centre(WidgetTester tester, Key key) =>
        tester.getCenter(find.byKey(key)).dx;

    testWidgets(
      'close together sit outside their lines, wide ones under, mirrored '
      'right to left',
      (tester) async {
        for (final (locale, side) in [
          (const Locale('en'), 1),
          (const Locale('ar'), -1),
        ]) {
          await pumpCard(
            tester,
            locale: locale,
            marking: (start: at(90), end: at(90.5)),
          );
          final wave = tester.getRect(find.byType(SingleChildScrollView));
          final line = side > 0
              ? wave.left + wave.width * at(90)
              : wave.right - wave.width * at(90);
          final start = side * (centre(tester, kStretchStartDiscKey) - line);
          final end = side * (centre(tester, kStretchEndDiscKey) - line);

          expect(start, lessThan(0), reason: '$locale');
          expect(end, greaterThan(0), reason: '$locale');
          expect(end - start, greaterThanOrEqualTo(28), reason: '$locale');

          await pumpCard(
            tester,
            locale: locale,
            marking: (start: at(20), end: at(100)),
          );
          final apart =
              side *
              (centre(tester, kStretchEndDiscKey) -
                  centre(tester, kStretchStartDiscKey));
          expect(
            apart,
            closeTo(wave.width * at(80) + 28, 0.5),
            reason: 'wide $locale',
          );
        }
      },
    );

    testWidgets('close together can each be dragged on its own', (
      tester,
    ) async {
      await pumpCard(tester, marking: (start: at(90), end: at(91)));
      final wave = tester.getRect(find.byType(SingleChildScrollView));
      await tester.drag(find.byKey(kStretchStartDiscKey), const Offset(-10, 0));
      final moved = marks.last.start;
      await tester.drag(find.byKey(kStretchEndDiscKey), const Offset(10, 0));
      expect((moved - at(90)) * wave.width, closeTo(-10, 1));
      expect((marks.last.end - at(91)) * wave.width, closeTo(10, 1));
    });

    bool shown(WidgetTester tester, Key key) => tester
        .widget<Visibility>(
          find.ancestor(of: find.byKey(key), matching: find.byType(Visibility)),
        )
        .visible;

    Future<void> openAtZoom(
      WidgetTester tester, {
      required String zoom,
      required double playhead,
      required ExcludeRangeDraft stretch,
      Locale locale = const Locale('en'),
    }) async {
      await pumpCard(tester, locale: locale, playhead: playhead);
      await tester.tap(find.text(zoom));
      await pumpCard(
        tester,
        locale: locale,
        playhead: playhead,
        marking: stretch,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opened at 2×, the wave moves only when a line is within 44 dp '
        'of the view edge, and a stretch wider than the view keeps its start '
        'disc in, left to right and right to left', (tester) async {
      for (final locale in [const Locale('en'), const Locale('ar')]) {
        for (final (start, end, moves) in [
          (68.5, 69.5, false),
          (85.2, 85.8, true),
          (95.5, 96.5, true),
          (30.0, 140.0, true),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await openAtZoom(
            tester,
            zoom: '2×',
            playhead: at(start),
            stretch: (start: at(start), end: at(end)),
            locale: locale,
          );
          final why = '$locale $start';
          expect(scrollPosition(tester).pixels > 0, moves, reason: why);
          expect(shown(tester, kStretchStartDiscKey), isTrue, reason: why);
          if (end > 100) {
            final wave = tester.getRect(find.byType(SingleChildScrollView));
            final from = locale.languageCode == 'ar' ? wave.right : wave.left;
            final gap = (centre(tester, kStretchStartDiscKey) - from).abs();
            expect(gap, closeTo(30, 0.5), reason: why);
          }
        }
      }
    });

    testWidgets('zooming with the stretch open keeps both discs shown, in '
        'and out', (tester) async {
      await pumpCard(
        tester,
        playhead: at(96),
        marking: (start: at(95.5), end: at(96.5)),
      );
      for (final zoom in ['2×', '4×', '2×', '1×', '4×', '1×']) {
        await tester.tap(find.text(zoom));
        await tester.pumpAndSettle();
        expect(shown(tester, kStretchStartDiscKey), isTrue, reason: zoom);
        expect(shown(tester, kStretchEndDiscKey), isTrue, reason: zoom);
      }
    });

    testWidgets('zoomed to 4× with a stretch open, a disc dragged outward '
        'stays in view', (tester) async {
      for (final px in [3.0, 20.0]) {
        await tester.pumpWidget(const SizedBox());
        final stretch = (start: at(55), end: at(65));
        await pumpCard(tester, playhead: at(60), marking: stretch);
        await tester.tap(find.text('4×'));
        await tester.pumpAndSettle();
        final wave = tester.getRect(find.byType(SingleChildScrollView));
        await pumpCard(
          tester,
          playhead: at(60),
          marking: (
            start: stretch.start,
            end: stretch.end + px / (wave.width * 4),
          ),
        );
        await tester.pumpAndSettle();
        expect(shown(tester, kStretchEndDiscKey), isTrue, reason: '$px px');
      }
    });

    testWidgets('can be brought as near as 250 ms, at each zoom', (
      tester,
    ) async {
      const wide = (start: 5 / 192, end: 20 / 192);
      await pumpCard(tester, marking: wide);
      final wave = tester.getRect(find.byType(SingleChildScrollView));
      for (final zoom in ['1×', '2×', '4×']) {
        await tester.tap(find.text(zoom));
        await pumpCard(tester, marking: wide);
        await tester.drag(
          find.byKey(kStretchEndDiscKey),
          Offset(-wave.width * 4, 0),
        );
        expect(
          marks.last.end - marks.last.start,
          closeTo(0.25 / 192, 1e-9),
          reason: zoom,
        );
      }
    });

    testWidgets('keep a hit area each that holds the disc, stays in the card '
        'and never overlaps the other; 44 wide unless the other is close', (
      tester,
    ) async {
      for (final (stretch, close) in [
        ((start: at(90), end: at(90.5)), true),
        ((start: at(20), end: at(100)), false),
        ((start: 0.0, end: at(100)), false),
        ((start: at(20), end: 1.0), false),
      ]) {
        await pumpCard(tester, locale: const Locale('pt'), marking: stretch);
        final card = tester.getRect(find.byType(CutWaveCard)).inflate(0.01);
        final areas = {
          for (final (label, key) in [
            ('Começo do trecho', kStretchStartDiscKey),
            ('Fim do trecho', kStretchEndDiscKey),
          ])
            key: tester.getRect(find.bySemanticsLabel(label)),
        };

        for (final entry in areas.entries) {
          expect(entry.value.height, 44);
          expect(card.expandToInclude(entry.value), card);
          expect(
            entry.value.width,
            close ? inInclusiveRange(28, 44.01) : closeTo(44, 0.01),
            reason: '$stretch',
          );
        }
        expect(
          areas[kStretchStartDiscKey]!.right,
          lessThanOrEqualTo(areas[kStretchEndDiscKey]!.left + 0.01),
        );
      }
    });
  });

  group('the discs of «Cortar» and of a stretch', () {
    for (final (name, locale, side) in [
      ('', const Locale('en'), 1.0),
      ('in Arabic ', const Locale('ar'), -1.0),
    ]) {
      for (final stretch in [false, true]) {
        final what = stretch ? 'stretch' : 'cut';
        final startKey = stretch ? kStretchStartDiscKey : kCutStartDiscKey;
        final endKey = stretch ? kStretchEndDiscKey : kCutEndDiscKey;

        Future<void> pump(WidgetTester tester, double from, double to) =>
            stretch
            ? pumpCard(tester, locale: locale, marking: (start: from, end: to))
            : pumpCard(tester, locale: locale, start: from, end: to);

        testWidgets('$name$what: each sits wholly outside its line, edge on '
            'it, and a drag from its middle moves only that end', (
          tester,
        ) async {
          await pump(tester, at(91), at(101));
          final wave = tester.getRect(find.byType(SingleChildScrollView));
          final (s, e) = (
            tester.getRect(find.byKey(startKey)),
            tester.getRect(find.byKey(endKey)),
          );
          final (lineS, lineE) = side > 0
              ? (
                  wave.left + wave.width * at(91),
                  wave.left + wave.width * at(101),
                )
              : (
                  wave.right - wave.width * at(91),
                  wave.right - wave.width * at(101),
                );
          expect(side > 0 ? s.right : s.left, closeTo(lineS, 1.5));
          expect(side > 0 ? e.left : e.right, closeTo(lineE, 1.5));
          final stroke = tester.getRect(
            find
                .byWidgetPredicate(
                  (w) =>
                      w is ColoredBox &&
                      w.color == AppColors.light.accent &&
                      w.child == null,
                )
                .first,
          );
          expect(stroke.bottom, greaterThanOrEqualTo(s.center.dy - 0.5));

          await tester.drag(
            find.byKey(startKey),
            Offset(side * -0.1 * wave.width, 0),
          );
          expect(
            stretch ? marks.last.start : starts.last,
            closeTo(at(91) - 0.1, 0.005),
          );
          expect(stretch ? marks.last.end : ends.length, stretch ? at(101) : 0);
        });

        testWidgets('$name$what: at the card\'s edges each disc rests wholly '
            'inside it; at the shortest length they are 2 apart and any '
            'point of a disc moves that disc', (tester) async {
          for (final (from, to) in [
            (0.0, at(0.5)),
            (at(191.5), 1.0),
            (0.0, 1.0),
          ]) {
            await pump(tester, from, to);
            final card = tester.getRect(find.byType(CutWaveCard));
            final a = tester.getRect(find.byKey(startKey));
            final b = tester.getRect(find.byKey(endKey));
            final (first, second) = side > 0 ? (a, b) : (b, a);
            expect(
              [
                first.left >= card.left - 0.01,
                second.right <= card.right + 0.01,
                second.left - first.right >= 1.99,
              ],
              everyElement(isTrue),
              reason: '$from-$to',
            );
          }

          await pump(tester, at(90), at(90.25));
          expect(
            side *
                (tester.getCenter(find.byKey(endKey)).dx -
                    tester.getCenter(find.byKey(startKey)).dx),
            closeTo(30, 0.5),
          );

          for (final (key, moves) in [(startKey, true), (endKey, false)]) {
            final r = tester.getRect(find.byKey(key));
            for (final x in [r.left + 1, r.right - 1]) {
              starts.clear();
              ends.clear();
              marks.clear();
              await tester.dragFrom(
                Offset(x, r.center.dy),
                Offset((moves ? -10 : 10) * side, 0),
              );
              expect(
                stretch
                    ? [
                        marks.isNotEmpty && marks.last.start != at(90),
                        marks.isNotEmpty && marks.last.end != at(90.25),
                      ]
                    : [starts.isNotEmpty, ends.isNotEmpty],
                moves ? [true, false] : [false, true],
                reason: '$x',
              );
            }
          }
        });
      }
    }
  });

  testWidgets('each disc at an end of the recording stays out of the side '
      'back-gesture strips, and without them rests at the card\'s edge, '
      'mirrored right to left', (tester) async {
    for (final (locale, rtl) in [
      (const Locale('en'), false),
      (const Locale('ar'), true),
    ]) {
      for (final (marking, startKey, endKey) in [
        (null, kCutStartDiscKey, kCutEndDiscKey),
        ((start: 0.0, end: 1.0), kStretchStartDiscKey, kStretchEndDiscKey),
      ]) {
        for (final strip in [30.0, 0.0]) {
          await pumpCard(
            tester,
            locale: locale,
            size: const Size(360, 800),
            marking: marking,
            sideGestures: strip,
          );
          final left = tester.getRect(find.byKey(rtl ? endKey : startKey));
          final right = tester.getRect(find.byKey(rtl ? startKey : endKey));
          final why = '$locale $startKey $strip';
          if (strip > 0) {
            expect(left.left, greaterThanOrEqualTo(strip), reason: why);
            expect(right.right, lessThanOrEqualTo(360 - strip), reason: why);
          } else {
            final card = tester.getRect(find.byType(CutWaveCard));
            expect(left.left, closeTo(card.left, 0.01), reason: why);
            expect(right.right, closeTo(card.right, 0.01), reason: why);
          }
        }
      }
    }
  });

  testWidgets('a tap on the wave seeks to the tapped fraction', (tester) async {
    final seeks = await pumpCard(tester);
    final wave = tester.getRect(find.byType(SingleChildScrollView));

    await tester.tapAt(Offset(wave.left + wave.width / 4, wave.center.dy));

    expect(seeks.single, closeTo(0.25, 0.01));
  });

  testWidgets('a drag on the wave seeks nothing and scrolls nothing', (
    tester,
  ) async {
    final seeks = await pumpCard(tester);
    await tester.tap(find.text('4×'));
    await tester.pump();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-120, 0),
    );

    expect(seeks, isEmpty);
    expect(scrollPosition(tester).pixels, 0);
  });

  testWidgets('2× and 4× draw the wave two and four times wider', (
    tester,
  ) async {
    await pumpCard(tester);
    final viewport = scrollPosition(tester).viewportDimension;
    expect(scrollPosition(tester).maxScrollExtent, 0);

    await tester.tap(find.text('2×'));
    await tester.pump();
    expect(scrollPosition(tester).maxScrollExtent, closeTo(viewport, 0.1));

    await tester.tap(find.text('4×'));
    await tester.pump();
    expect(scrollPosition(tester).maxScrollExtent, closeTo(3 * viewport, 0.1));
  });

  testWidgets('at 4× the part shown keeps the playhead in view', (
    tester,
  ) async {
    await pumpCard(tester, playhead: 0.9);

    await tester.tap(find.text('4×'));
    await tester.pump();
    await tester.pump();

    final position = scrollPosition(tester);
    final playheadX = 0.9 * position.viewportDimension * 4;
    expect(playheadX, greaterThan(position.pixels));
    expect(playheadX, lessThan(position.pixels + position.viewportDimension));
  });

  testWidgets('in Arabic a tap seeks from the right end', (tester) async {
    final seeks = await pumpCard(tester, locale: const Locale('ar'));
    final wave = tester.getRect(find.byType(SingleChildScrollView));

    await tester.tapAt(Offset(wave.right - wave.width / 4, wave.center.dy));

    expect(seeks.single, closeTo(0.25, 0.01));
  });

  testWidgets('in Arabic at 4× the playhead is drawn inside the band', (
    tester,
  ) async {
    await pumpCard(tester, playhead: 0.9, locale: const Locale('ar'));
    await tester.tap(find.text('4×'));
    await tester.pump();
    await tester.pump();

    final band = tester.getRect(find.byType(SingleChildScrollView));
    expect(scrollPosition(tester).maxScrollExtent, greaterThan(0));
    final playhead = tester
        .widgetList<ColoredBox>(find.byType(ColoredBox))
        .map((w) => tester.getRect(find.byWidget(w)))
        .singleWhere((r) => r.width == 2);
    expect(playhead.center.dx, greaterThan(band.left));
    expect(playhead.center.dx, lessThan(band.right));
  });

  testWidgets('a screen reader moves the playhead with increase and decrease', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final seeks = await pumpCard(tester, playhead: 0.5);
    final band = find.semantics.byValue('50%');

    tester.semantics.performAction(band, SemanticsAction.increase);
    tester.semantics.performAction(band, SemanticsAction.decrease);

    expect(seeks, [closeTo(0.55, 0.001), closeTo(0.45, 0.001)]);
    handle.dispose();
  });

  testWidgets('the selector is 40 high and keeps its own width', (
    tester,
  ) async {
    await pumpCard(tester);

    final selector = tester.getSize(find.byType(AppSelector));
    expect(selector.height, 40);
    expect(selector.width, lessThanOrEqualTo(200));
  });

  testWidgets('at text scale 2.0 «Ver de perto» and the selector fit', (
    tester,
  ) async {
    await pumpCard(
      tester,
      scale: 2.0,
      size: const Size(360, 800),
      locale: const Locale('pt'),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('4×'), findsOneWidget);
  });

  testWidgets('with nothing taken off the whole recording stays', (
    tester,
  ) async {
    await pumpCard(tester, locale: const Locale('pt'));

    expect(find.text('Começo 0:00'), findsOneWidget);
    expect(find.text('Fica com 3:12'), findsOneWidget);
    expect(find.text('Fim 3:12'), findsOneWidget);
  });

  testWidgets('dragging the start disc a quarter of the wave moves the start '
      'there, and the end disc likewise', (tester) async {
    await pumpCard(tester, locale: const Locale('pt'));
    final wave = tester.getRect(find.byType(SingleChildScrollView));

    await tester.drag(
      find.bySemanticsLabel('Começo: arraste para tirar o começo'),
      Offset(wave.width / 4, 0),
    );
    await tester.drag(
      find.bySemanticsLabel('Fim: arraste para tirar o fim'),
      Offset(-wave.width / 4, 0),
    );

    expect(starts.last, closeTo(0.25, 0.01));
    expect(ends.last, closeTo(0.75, 0.01));
  });

  testWidgets('in Arabic the start disc sits at the right end and a drag to '
      'the left moves the start forward', (tester) async {
    await pumpCard(tester, locale: const Locale('ar'));
    final wave = tester.getRect(find.byType(SingleChildScrollView));
    final disc = find.byKey(kCutStartDiscKey);

    final discAt = tester.getCenter(disc).dx;
    await tester.drag(disc, Offset(-wave.width / 4, 0));

    expect(discAt, closeTo(wave.right + 2, 1));
    expect(starts.last, closeTo(0.25, 0.01));
  });

  for (final (name, locale, side, startLabel) in [
    ('', const Locale('pt'), 1.0, 'Começo: arraste para tirar o começo'),
    ('in Arabic ', const Locale('ar'), -1.0, 'البداية: اسحب لحذف البداية'),
  ]) {
    testWidgets('${name}at 2× near the end the end disc stays after its line, '
        'below the wave, and drags; the start disc out of view is gone', (
      tester,
    ) async {
      await pumpCard(
        tester,
        locale: locale,
        playhead: 0.9,
        start: 0.3,
        end: 0.7,
      );
      await tester.tap(find.text('2×'));
      await tester.pump();
      await tester.pump();
      final wave = tester.getRect(find.byType(SingleChildScrollView));
      final disc = find.byKey(kCutEndDiscKey);
      final lineX = side > 0
          ? wave.left + 0.4 * wave.width
          : wave.right - 0.4 * wave.width;

      final at = tester.getCenter(disc);
      await tester.drag(disc, Offset(side * 0.1 * wave.width, 0));

      expect(at.dx, closeTo(lineX + side * 14, 1));
      expect(at.dy, greaterThan(wave.bottom - 4));
      expect(ends.last, closeTo(0.75, 0.005));
      expect(find.semantics.byLabel(startLabel), findsNothing);
    });
  }

  testWidgets('marking 70-92 s shows «Começa 1:10», «Trecho de 0:22» and '
      '«Acaba 1:32», and the two discs of the stretch instead of the ends', (
    tester,
  ) async {
    await pumpCard(
      tester,
      locale: const Locale('pt'),
      marking: (start: at(70), end: at(92)),
    );

    expect(find.text('Começa 1:10'), findsOneWidget);
    expect(find.text('Trecho de 0:22'), findsOneWidget);
    expect(find.text('Acaba 1:32'), findsOneWidget);
    expect(find.bySemanticsLabel('Começo do trecho'), findsOneWidget);
    expect(find.bySemanticsLabel('Fim do trecho'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Começo: arraste para tirar o começo'),
      findsNothing,
    );
    expect(find.text('Fica com 3:12'), findsNothing);
  });

  testWidgets('while marking, a disc cannot be dragged past either end', (
    tester,
  ) async {
    await pumpCard(
      tester,
      locale: const Locale('pt'),
      start: at(12),
      end: at(178),
      marking: (start: at(20), end: at(40)),
    );
    final wave = tester.getRect(find.byType(SingleChildScrollView));

    await tester.drag(
      find.bySemanticsLabel('Começo do trecho'),
      Offset(-wave.width / 4, 0),
    );
    final startStop = marks.last.start * 192;
    await tester.drag(
      find.bySemanticsLabel('Fim do trecho'),
      Offset(wave.width, 0),
    );

    expect(startStop, closeTo(12, 0.01));
    expect(marks.last.end * 192, closeTo(178, 0.01));
  });

  testWidgets(
    'each stretch taken out is heard as «Aqui um trecho foi tirado»',
    (tester) async {
      await pumpCard(
        tester,
        locale: const Locale('pt'),
        takenOut: [
          ExcludedRange(startFraction: at(70), endFraction: at(92)),
          ExcludedRange(startFraction: at(120), endFraction: at(130)),
        ],
      );

      expect(
        find.bySemanticsLabel('Aqui um trecho foi tirado'),
        findsNWidgets(2),
      );
    },
  );

  group('divided at 1:12 and 2:05 with the start at 0:12', () {
    final parts = <WavePart>[
      (start: at(12), end: at(72), out: false),
      (start: at(72), end: at(125), out: true),
      (start: at(125), end: 1, out: false),
    ];

    testWidgets('each division is heard as «Divisão em» its time', (
      tester,
    ) async {
      await pumpCard(tester, locale: const Locale('pt'), parts: parts);

      expect(find.bySemanticsLabel('Divisão em 1:12'), findsOneWidget);
      expect(find.bySemanticsLabel('Divisão em 2:05'), findsOneWidget);
    });

    testWidgets('the parts are named in order, centred on their parts', (
      tester,
    ) async {
      await pumpCard(tester, locale: const Locale('pt'), parts: parts);
      final wave = tester.getRect(find.byType(SingleChildScrollView));

      for (final (i, part) in parts.indexed) {
        final name = tester.getCenter(find.text('Parte ${i + 1}'));
        final middle = wave.left + (part.start + part.end) / 2 * wave.width;
        expect(name.dx, closeTo(middle, 1));
      }
    });

    testWidgets('no disc is drawn and a tap on a division only seeks', (
      tester,
    ) async {
      final seeks = await pumpCard(tester, parts: parts);
      final wave = tester.getRect(find.byType(SingleChildScrollView));

      await tester.tapAt(
        Offset(wave.left + at(72) * wave.width, wave.center.dy),
      );

      expect(find.byKey(kCutStartDiscKey), findsNothing);
      expect(find.byKey(kCutEndDiscKey), findsNothing);
      expect(seeks.single, closeTo(at(72), 0.01));
      expect(starts, isEmpty);
      expect(ends, isEmpty);
    });
  });

  group('dragging a disc', () {
    late ValueNotifier<ExcludeRangeDraft> stretch;
    late ValueNotifier<double> cutStart;

    Future<void> pumpHosted(
      WidgetTester tester, {
      ExcludeRangeDraft? marking,
      Locale locale = const Locale('en'),
    }) async {
      stretch = ValueNotifier(marking ?? (start: 0.0, end: 1.0));
      cutStart = ValueNotifier(0);
      await pumpAtTextScale(tester, locale: locale, child: const Text('base'));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push(
          CupertinoPageRoute<void>(
            builder: (_) => Scaffold(
              body: ListenableBuilder(
                listenable: Listenable.merge([stretch, cutStart]),
                builder: (_, _) => CutWaveCard(
                  bars: bars,
                  playheadFraction: stretch.value.start,
                  onSeek: (_) {},
                  total: const Duration(seconds: 192),
                  start: cutStart.value,
                  end: 1,
                  kept: const Duration(seconds: 192),
                  onStartChanged: (f) => cutStart.value = f,
                  onEndChanged: (_) {},
                  marking: marking == null ? null : stretch.value,
                  markedLength: const Duration(seconds: 22),
                  onMarkingChanged: (m) => stretch.value = m,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    bool shown(WidgetTester tester, Key key) => tester
        .widget<Visibility>(
          find.ancestor(of: find.byKey(key), matching: find.byType(Visibility)),
        )
        .visible;

    Future<TestGesture> holdDiscAtEdge(
      WidgetTester tester,
      Key key, {
      bool right = true,
    }) async {
      final wave = tester.getRect(find.byType(SingleChildScrollView));
      final disc = tester.getCenter(find.byKey(key));
      final side = right ? 1.0 : -1.0;
      final gesture = await tester.startGesture(disc);
      final edge = right ? wave.right : wave.left;
      for (var x = disc.dx; (edge - 4 * side - x) * side > 0; x += 10 * side) {
        await gesture.moveTo(Offset(x, disc.dy));
      }
      await gesture.moveTo(Offset(edge + 20 * side, disc.dy));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return gesture;
    }

    Future<TestGesture> holdEndDiscAtRightEdge(WidgetTester tester) =>
        holdDiscAtEdge(tester, kStretchEndDiscKey);

    for (final zoom in ['2×', '4×']) {
      testWidgets('at $zoom the view follows the end disc dragged outward, '
          'and letting go leaves both where they are', (tester) async {
        await pumpHosted(tester, marking: (start: at(60), end: at(75)));
        await tester.tap(find.text(zoom));
        await tester.pumpAndSettle();
        final offset = scrollPosition(tester).pixels;
        final end = stretch.value.end;

        final gesture = await holdEndDiscAtRightEdge(tester);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(
          scrollPosition(tester).pixels,
          greaterThan(offset),
          reason: zoom,
        );
        expect(stretch.value.end, greaterThan(end), reason: zoom);
        expect(shown(tester, kStretchEndDiscKey), isTrue, reason: zoom);
        expect(
          tester.getCenter(find.byKey(kStretchEndDiscKey)).dx,
          lessThanOrEqualTo(
            tester.getRect(find.byType(SingleChildScrollView)).right + 16,
          ),
        );

        await gesture.up();
        await tester.pump();
        final released = scrollPosition(tester).pixels;
        final releasedEnd = stretch.value.end;
        await tester.pump(const Duration(seconds: 1));

        expect(scrollPosition(tester).pixels, released, reason: zoom);
        expect(stretch.value.end, releasedEnd, reason: zoom);
        expect(shown(tester, kStretchEndDiscKey), isTrue, reason: zoom);
      });
    }

    testWidgets('at 4× the view stops at the recording\'s end', (tester) async {
      await pumpHosted(tester, marking: (start: at(150), end: at(185)));
      await tester.tap(find.text('4×'));
      await tester.pumpAndSettle();

      final gesture = await holdEndDiscAtRightEdge(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      await gesture.up();

      expect(stretch.value.end, closeTo(1, 1e-3));
      expect(
        scrollPosition(tester).pixels,
        closeTo(scrollPosition(tester).maxScrollExtent, 0.5),
      );
    });

    testWidgets('in «Cortar» at 4× the view follows the start disc and stays '
        'there after letting go', (tester) async {
      await pumpHosted(tester);
      await tester.tap(find.text('4×'));
      await tester.pumpAndSettle();
      final wave = tester.getRect(find.byType(SingleChildScrollView));
      final disc = tester.getCenter(find.byKey(kCutStartDiscKey));

      final gesture = await tester.startGesture(disc);
      for (var x = disc.dx; x < wave.right - 4; x += 10) {
        await gesture.moveTo(Offset(x, disc.dy));
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      final released = scrollPosition(tester).pixels;
      cutStart.value += 0.001;
      stretch.value = (start: 0.002, end: 1.0);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(released, greaterThan(0));
      expect(scrollPosition(tester).pixels, released);
      expect(shown(tester, kCutStartDiscKey), isTrue);
    });

    for (final (name, locale, key, right) in [
      (
        'start disc to the left edge',
        const Locale('en'),
        kStretchStartDiscKey,
        false,
      ),
      (
        'end disc to the left edge in Arabic',
        const Locale('ar'),
        kStretchEndDiscKey,
        false,
      ),
      (
        'start disc to the right edge in Arabic',
        const Locale('ar'),
        kStretchStartDiscKey,
        true,
      ),
    ]) {
      testWidgets('at 4× the $name follows the disc outward', (tester) async {
        await pumpHosted(
          tester,
          locale: locale,
          marking: (start: at(100), end: at(115)),
        );
        await tester.tap(find.text('4×'));
        await tester.pumpAndSettle();
        final before = scrollPosition(tester).pixels;
        final mark = stretch.value;
        final rtl = locale.languageCode == 'ar';
        final isStart = key == kStretchStartDiscKey;

        final gesture = await holdDiscAtEdge(tester, key, right: right);

        expect(
          scrollPosition(tester).pixels,
          right != rtl ? greaterThan(before) : lessThan(before),
        );
        expect(
          isStart ? stretch.value.start : stretch.value.end,
          isStart ? lessThan(mark.start) : greaterThan(mark.end),
        );
        expect(shown(tester, key), isTrue);
        await gesture.up();
      });
    }

    testWidgets('a frame a second long moves the view at most 30 dp', (
      tester,
    ) async {
      await pumpHosted(tester, marking: (start: at(60), end: at(75)));
      await tester.tap(find.text('4×'));
      await tester.pumpAndSettle();
      final before = scrollPosition(tester).pixels;

      final gesture = await holdEndDiscAtRightEdge(tester);

      expect(scrollPosition(tester).pixels - before, inInclusiveRange(1, 30));
      await gesture.up();
    });

    testWidgets('a disc stopped by a bound stops the view too', (tester) async {
      await pumpHosted(tester, marking: (start: at(60), end: at(75)));
      await tester.tap(find.text('4×'));
      await tester.pumpAndSettle();
      final before = scrollPosition(tester).pixels;

      final gesture = await holdDiscAtEdge(tester, kStretchStartDiscKey);

      expect(scrollPosition(tester).pixels, before);
      expect(shown(tester, kStretchStartDiscKey), isTrue);
      await gesture.up();
    });

    testWidgets('at 1× the view does not move', (tester) async {
      await pumpHosted(tester, marking: (start: at(60), end: at(75)));

      final gesture = await holdEndDiscAtRightEdge(tester);
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();

      expect(scrollPosition(tester).pixels, 0);
      expect(stretch.value.end, closeTo(1, 1e-3));
    });

    testWidgets('on a drag from any point of the start disc, even the '
        'outermost, the disc moves and the screen is not left', (tester) async {
      await pumpHosted(tester);
      final disc = tester.getRect(find.byKey(kCutStartDiscKey));

      for (final x in [1.0, 3.0, 19.0]) {
        cutStart.value = 0;
        await tester.pump();
        final gesture = await tester.startGesture(Offset(x, disc.center.dy));
        for (var i = 1; i <= 8; i++) {
          await gesture.moveBy(const Offset(10, 0));
        }
        await gesture.up();
        await tester.pumpAndSettle();

        expect(cutStart.value, greaterThan(0.05), reason: 'x=$x');
        expect(find.byType(CutWaveCard), findsOneWidget, reason: 'x=$x');
        expect(find.text('base'), findsNothing, reason: 'x=$x');
      }
    });

    testWidgets('the back gesture from the edge, away from the discs, still '
        'goes back', (tester) async {
      await pumpHosted(tester);

      final gesture = await tester.startGesture(const Offset(2, 400));
      for (var i = 1; i <= 20; i++) {
        await gesture.moveBy(const Offset(15, 0));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(CutWaveCard), findsNothing);
      expect(find.text('base'), findsOneWidget);
    });
  });
}
