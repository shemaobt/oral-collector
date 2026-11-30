import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';

const _labels = ['Tudo', 'Falta algo · 9', 'Esperando · 3'];

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  var _chosen = 0;

  @override
  Widget build(BuildContext context) => AppSelector(
    labels: _labels,
    selectedIndex: _chosen,
    onChanged: (index) => setState(() => _chosen = index),
  );
}

String? _focusedPart() {
  String? label;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
    final widget = e.widget;
    if (widget is Semantics && widget.excludeSemantics) {
      label = widget.properties.label;
      return false;
    }
    return true;
  });
  return label;
}

void main() {
  testWidgets('every part takes focus, and Enter keeps it on the part chosen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: _Host()),
      ),
    );

    final visited = <String?>[];
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      visited.add(_focusedPart());
    }
    expect(visited, _labels);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(_focusedPart(), 'Esperando · 3');
  });
}
