import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_tick.dart';
import 'package:oral_collector/shared/widgets/hand_cut_rect.dart';

void main() {
  testWidgets('a one-line consent keeps its tick at the top, 2 below the row', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTick(
            marked: false,
            onChanged: (_) {},
            label: 'I agree.',
            sentence: true,
          ),
        ),
      ),
    );
    final box = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is HandCutRectPainter,
    );
    final top = tester.getTopLeft(find.byType(AppTick)).dy;

    expect(tester.getTopLeft(box).dy - top, 2);
  });

  testWidgets('a tick with a semantic label is read by it and shows no text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTick(
            marked: true,
            onChanged: (_) {},
            semanticLabel: 'Mark Atos',
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Mark Atos')),
      isSemantics(isChecked: true),
    );
    expect(find.text('Mark Atos'), findsNothing);
  });
}
