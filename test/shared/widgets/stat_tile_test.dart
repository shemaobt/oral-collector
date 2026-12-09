import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/shrink_to_widest_word.dart';
import 'package:oral_collector/shared/widgets/stat_tile.dart';

import '../../support/text_scale.dart';

void main() {
  testWidgets('a tile says what it is told to say, apart from what it shows', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAtTextScale(
      tester,
      child: const Scaffold(
        body: StatTile(
          value: '9',
          label: 'sem ficha',
          semanticLabel: '9 gravações sem ficha completa',
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('9 gravações sem ficha completa'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('a tile that opens ends in the next sign', (tester) async {
    Future<void> pump({required bool opens}) => pumpAtTextScale(
      tester,
      child: Scaffold(
        body: StatTile(value: '9', label: 'sem ficha', opens: opens),
      ),
    );
    bool endsInNext() => find
        .byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.next)
        .evaluate()
        .isNotEmpty;

    await pump(opens: false);
    expect(endsInNext(), isFalse);
    await pump(opens: true);
    expect(endsInNext(), isTrue);
  });

  testWidgets('a tile with a tap is one button the whole tile wide', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpAtTextScale(
      tester,
      child: Scaffold(
        body: StatTile(
          value: '9',
          label: 'sem ficha',
          opens: true,
          semanticLabel: '9 gravações sem ficha completa. Ver quais',
          onTap: () => taps++,
        ),
      ),
    );

    expect(
      tester.getSemantics(
        find.bySemanticsLabel('9 gravações sem ficha completa. Ver quais'),
      ),
      isSemantics(isButton: true, hasTapAction: true),
    );
    final corner =
        tester.getTopLeft(find.byType(StatTile)) + const Offset(2, 2);
    await tester.tapAt(corner);
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('a tile without a tap is not a button', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpAtTextScale(
      tester,
      child: const Scaffold(
        body: StatTile(value: '9', label: 'sem ficha'),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('9 sem ficha')),
      isNot(isSemantics(isButton: true)),
    );
    semantics.dispose();
  });

  testWidgets('a number wider than its tile shrinks to fit, never cut', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      child: const Scaffold(
        body: SizedBox(
          width: 120,
          child: StatTile(value: '1240 h 20 min', label: 'horas gravadas'),
        ),
      ),
    );

    final tile = tester.getRect(find.byType(StatTile));
    final numbers = find.byType(BrushNumber).evaluate();
    expect(numbers, isNotEmpty);
    for (final number in numbers) {
      final finder = find.byWidget(number.widget);
      final rect = tester.getRect(finder);
      expect(rect.height, lessThan(tester.getSize(finder).height));
      expect(rect.left, greaterThanOrEqualTo(tile.left));
      expect(rect.right, lessThanOrEqualTo(tile.right));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tile in no width, and a label in tight bounds, both lay out', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      child: const Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 0,
              child: StatTile(value: '9', label: 'gravações'),
            ),
            SizedBox(
              width: 20,
              height: 30,
              child: ShrinkToWidestWord(child: Text('gravações')),
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
