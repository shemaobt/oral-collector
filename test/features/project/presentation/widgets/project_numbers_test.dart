import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/widgets/project_numbers.dart';
import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../../../support/text_scale.dart';

const _project = Project(
  id: 'p1',
  name: 'P',
  languageId: 'l1',
  recordingCount: 1240,
  totalDurationSeconds: 37200,
);

Future<void> _pump(WidgetTester tester, int? withoutRecord) => pumpAtTextScale(
  tester,
  child: Scaffold(
    body: ProjectNumbers(
      project: _project,
      withoutRecord: withoutRecord,
      onIncomplete: () {},
    ),
  ),
);

Color? _ink(WidgetTester tester, String digits) => tester
    .widget<BrushNumber>(
      find.byWidgetPredicate((w) => w is BrushNumber && w.text == digits),
    )
    .color;

void main() {
  testWidgets('one recording is spoken in the singular', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, 1);

    expect(
      find.bySemanticsLabel('1 recording without a complete record. See which'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('with nothing missing the number keeps its sign, in plain ink', (
    tester,
  ) async {
    await _pump(tester, 0);

    expect(_ink(tester, '0'), _ink(tester, '1240'));
    expect(
      find.byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.next),
      findsOneWidget,
    );
  });

  testWidgets('with something missing the number is in the accent', (
    tester,
  ) async {
    await _pump(tester, 3);

    expect(_ink(tester, '3'), isNot(_ink(tester, '1240')));
  });

  testWidgets('a wide number on a phone shrinks to fit, never cut', (
    tester,
  ) async {
    await _pump(tester, 1240);

    expect(tester.takeException(), isNull);
    final row = tester.getRect(find.byType(ProjectNumbers));
    final numbers = find.byType(BrushNumber).evaluate();
    expect(numbers, isNotEmpty);
    for (final number in numbers) {
      final finder = find.byWidget(number.widget);
      final rect = tester.getRect(finder);
      expect(rect.right, lessThanOrEqualTo(row.right));
    }
    final wide = find
        .byWidgetPredicate((w) => w is BrushNumber && w.text == '1240')
        .first;
    expect(tester.getRect(wide).height, lessThan(tester.getSize(wide).height));
  });
}
