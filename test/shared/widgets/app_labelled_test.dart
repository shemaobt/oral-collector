import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/app_field.dart';
import 'package:oral_collector/shared/widgets/app_labelled.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';

void main() {
  testWidgets('a screen reader hears the label with the piece under it, once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              const AppLabelled(label: 'Name', child: AppField()),
              AppLabelled(
                label: 'Sex',
                child: AppSelector(
                  labels: const ['Female', 'Male'],
                  selectedIndex: null,
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(label: 'Name', isTextField: true),
    );
    expect(find.bySemanticsLabel('Name'), findsOneWidget);
    expect(find.bySemanticsLabel('Sex'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Female')),
      isSemantics(label: 'Female', isChecked: false),
    );
    handle.dispose();
  });
}
