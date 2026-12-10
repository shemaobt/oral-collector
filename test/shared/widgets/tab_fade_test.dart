import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_shell/tab_fade.dart';

void main() {
  late List<int> taps;
  late List<FocusNode> fields;

  setUp(() {
    taps = [0, 0, 0];
    fields = [FocusNode(), FocusNode(), FocusNode()];
  });

  tearDown(() {
    for (final node in fields) {
      node.dispose();
    }
  });

  Widget tab(int i) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => taps[i]++,
    child: Column(children: [TextField(focusNode: fields[i])]),
  );

  Widget shell(int index) => MaterialApp(
    home: Material(
      child: TabFade(currentIndex: index, children: [tab(0), tab(1), tab(2)]),
    ),
  );

  testWidgets('a tap during the fade-out reaches no tab', (tester) async {
    await tester.pumpWidget(shell(0));
    await tester.pumpWidget(shell(1));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapAt(const Offset(400, 300));

    expect(taps, [0, 0, 0]);
  });

  testWidgets('the keyboard never lands in a hidden tab', (tester) async {
    await tester.pumpWidget(shell(0));
    fields[0].requestFocus();
    await tester.pump();
    await tester.pumpWidget(shell(1));
    await tester.pumpAndSettle();

    final reached = <int>{};
    for (var press = 0; press < 6; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (var i = 0; i < fields.length; i++) {
        if (fields[i].hasFocus) reached.add(i);
      }
    }

    expect(reached, {1});
  });
}
