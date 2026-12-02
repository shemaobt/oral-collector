import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';

import '../../../../support/text_scale.dart';

void main() {
  final bars = List<double>.filled(2000, 0.5);

  Future<List<double>> pumpCard(
    WidgetTester tester, {
    double playhead = 0,
  }) async {
    final seeks = <double>[];
    await pumpAtTextScale(
      tester,
      theme: AppTheme.lightTheme,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: CutWaveCard(
          bars: bars,
          playheadFraction: playhead,
          onSeek: seeks.add,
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
}
