import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';

import '../../../../support/text_scale.dart';

void main() {
  final bars = List<double>.filled(2000, 0.5);
  late List<double> starts;
  late List<double> ends;

  Future<List<double>> pumpCard(
    WidgetTester tester, {
    double playhead = 0,
    double start = 0,
    double end = 1,
    Locale locale = const Locale('en'),
    double scale = 1.0,
    Size size = kPhoneSize,
  }) async {
    final seeks = <double>[];
    starts = [];
    ends = [];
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
        ),
      ),
    );
    return seeks;
  }

  ScrollPosition scrollPosition(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position;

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

    expect(discAt, closeTo(wave.right, 1));
    expect(starts.last, closeTo(0.25, 0.01));
  });

  for (final (name, locale, side, startLabel) in [
    ('', const Locale('pt'), 1.0, 'Começo: arraste para tirar o começo'),
    ('in Arabic ', const Locale('ar'), -1.0, 'البداية: اسحب لحذف البداية'),
  ]) {
    testWidgets('${name}at 2× near the end the end disc stays under its line, '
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

      expect(at.dx, closeTo(lineX, 1));
      expect(at.dy, greaterThan(wave.bottom - 4));
      expect(ends.last, closeTo(0.75, 0.005));
      expect(find.semantics.byLabel(startLabel), findsNothing);
    });
  }
}
