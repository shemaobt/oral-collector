import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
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
}
