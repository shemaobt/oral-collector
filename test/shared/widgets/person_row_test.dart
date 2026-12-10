import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/person_row.dart';

Future<void> _pump(WidgetTester t, PersonRow row) => t.pumpWidget(
  MaterialApp(
    home: Scaffold(body: SizedBox(width: 400, child: row)),
  ),
);

void main() {
  testWidgets('shows initials, name and the place under it', (t) async {
    await _pump(
      t,
      PersonRow(
        name: 'Seu Joaquim',
        initials: 'SJ',
        place: 'Nonoai',
        onTap: () {},
      ),
    );

    expect(find.text('SJ'), findsOneWidget);
    expect(find.text('Seu Joaquim'), findsOneWidget);
    expect(find.text('Nonoai'), findsOneWidget);
    expect(t.getSize(find.byType(PersonRow)).height, greaterThanOrEqualTo(62));
  });

  testWidgets('a person with no place has no second line', (t) async {
    await _pump(
      t,
      PersonRow(name: 'Seu Jorge', initials: 'SJ', place: ' ', onTap: () {}),
    );

    expect(find.byType(Text), findsNWidgets(2));
  });

  testWidgets('only the chosen one carries the check', (t) async {
    await _pump(t, PersonRow(name: 'A', initials: 'A', onTap: () {}));
    expect(find.byType(BrushSign), findsNothing);

    await _pump(
      t,
      PersonRow(name: 'A', initials: 'A', chosen: true, onTap: () {}),
    );
    expect(find.byType(BrushSign), findsOneWidget);
  });

  testWidgets('a tap reaches onTap', (t) async {
    var taps = 0;
    await _pump(t, PersonRow(name: 'A', initials: 'A', onTap: () => taps++));

    await t.tap(find.byType(PersonRow));

    expect(taps, 1);
  });
}
