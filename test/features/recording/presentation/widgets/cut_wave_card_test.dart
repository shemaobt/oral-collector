import 'dart:ui';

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
        'and never overlaps the other', (tester) async {
      for (final stretch in [
        (start: at(90), end: at(90.5)),
        (start: 0.0, end: at(0.5)),
        (start: at(191.5), end: 1.0),
        (start: at(20), end: at(100)),
      ]) {
        await pumpCard(tester, locale: const Locale('pt'), marking: stretch);
        final card = tester.getRect(find.byType(CutWaveCard));
        final areas = {
          for (final (label, key) in [
            ('Começo do trecho', kStretchStartDiscKey),
            ('Fim do trecho', kStretchEndDiscKey),
          ])
            key: tester.getRect(find.bySemanticsLabel(label)),
        };

        for (final entry in areas.entries) {
          expect(entry.value.height, 44);
          expect(entry.value.width, inInclusiveRange(28, 44.01));
          expect(card.contains(entry.value.centerLeft), isTrue);
          expect(card.inflate(0.01).contains(entry.value.centerRight), isTrue);
          final disc = tester.getRect(find.byKey(entry.key));
          expect(entry.value.contains(disc.centerLeft), isTrue);
          expect(entry.value.inflate(0.01).contains(disc.centerRight), isTrue);
        }
        expect(
          areas[kStretchStartDiscKey]!.right,
          lessThanOrEqualTo(areas[kStretchEndDiscKey]!.left + 0.01),
        );
      }
    });
  });

  group('the discs of «Cortar» and of a stretch', () {
    for (final locale in [const Locale('en'), const Locale('ar')]) {
      testWidgets('${locale.languageCode}: at the card\'s edges each disc '
          'rests wholly inside it, 2 apart at least, in a cut and a stretch', (
        tester,
      ) async {
        final rtl = locale.languageCode == 'ar';
        for (final (from, to) in [
          (0.0, at(0.5)),
          (at(191.5), 1.0),
          (0.0, 1.0),
        ]) {
          for (final stretch in [false, true]) {
            await tester.pumpWidget(const SizedBox());
            await pumpCard(
              tester,
              locale: locale,
              start: stretch ? 0 : from,
              end: stretch ? 1 : to,
              marking: stretch ? (start: from, end: to) : null,
            );
            final card = tester.getRect(find.byType(CutWaveCard));
            final a = tester.getRect(
              find.byKey(stretch ? kStretchStartDiscKey : kCutStartDiscKey),
            );
            final b = tester.getRect(
              find.byKey(stretch ? kStretchEndDiscKey : kCutEndDiscKey),
            );
            final first = rtl ? b : a;
            final second = rtl ? a : b;
            final why = '$locale $from-$to $stretch';
            expect(
              first.left,
              greaterThanOrEqualTo(card.left - 0.01),
              reason: why,
            );
            expect(
              second.right,
              lessThanOrEqualTo(card.right + 0.01),
              reason: why,
            );
            expect(
              second.left - first.right,
              greaterThanOrEqualTo(1.99),
              reason: why,
            );
          }
        }
      });
    }

    testWidgets('each line runs down to the middle of its disc', (
      tester,
    ) async {
      for (final stretch in [false, true]) {
        await pumpCard(
          tester,
          start: stretch ? 0 : at(20),
          end: stretch ? 1 : at(100),
          marking: stretch ? (start: at(20), end: at(100)) : null,
        );
        final line = tester.getRect(
          find
              .byWidgetPredicate(
                (w) =>
                    w is ColoredBox &&
                    w.color == AppColors.light.accent &&
                    w.child == null,
              )
              .first,
        );
        final disc = tester.getRect(
          find.byKey(stretch ? kStretchStartDiscKey : kCutStartDiscKey),
        );
        expect(line.bottom, greaterThanOrEqualTo(disc.center.dy - 0.5));
      }
    });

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

        double facing(WidgetTester tester, Key key, bool start) {
          final r = tester.getRect(find.byKey(key));
          return (start == (side > 0)) ? r.right : r.left;
        }

        testWidgets('$name$what: each sits wholly outside its line, edge on '
            'it, and a drag from its middle moves only that end', (
          tester,
        ) async {
          await pump(tester, at(91), at(101));
          final wave = tester.getRect(find.byType(SingleChildScrollView));
          double line(double f) => side > 0
              ? wave.left + wave.width * f
              : wave.right - wave.width * f;

          expect(facing(tester, startKey, true), closeTo(line(at(91)), 1.5));
          expect(facing(tester, endKey, false), closeTo(line(at(101)), 1.5));
          expect(
            side *
                (tester.getCenter(find.byKey(endKey)).dx -
                    tester.getCenter(find.byKey(startKey)).dx),
            greaterThan(28),
          );

          await tester.drag(
            find.byKey(startKey),
            Offset(side * -0.1 * wave.width, 0),
          );
          final moved = stretch
              ? marks.last
              : (start: starts.last, end: at(101));
          expect(moved.start, closeTo(at(91) - 0.1, 0.005));
          expect(moved.end, at(101));
          await tester.drag(
            find.byKey(endKey),
            Offset(side * 0.1 * wave.width, 0),
          );
          expect(
            stretch ? marks.last.end : ends.last,
            closeTo(at(101) + 0.1, 0.005),
          );
        });

        testWidgets('$name$what: at the shortest length they are 2 apart, '
            'and any point of a disc moves that disc', (tester) async {
          await pump(tester, at(90), at(90.25));
          final s = tester.getRect(find.byKey(startKey));
          final e = tester.getRect(find.byKey(endKey));
          expect(side * (e.center.dx - s.center.dx), closeTo(30, 0.5));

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
              final startMoved = stretch
                  ? marks.isNotEmpty && marks.last.start != at(90)
                  : starts.isNotEmpty;
              final endMoved = stretch
                  ? marks.isNotEmpty && marks.last.end != at(90.25)
                  : ends.isNotEmpty;
              expect(moves ? startMoved : endMoved, isTrue, reason: '$x');
              expect(moves ? endMoved : startMoved, isFalse, reason: '$x');
            }
          }
        });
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
}
