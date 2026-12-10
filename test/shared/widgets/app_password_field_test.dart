import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_password_field.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../support/text_scale.dart';

Future<void> _pump(WidgetTester tester, double scale) async {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await pumpAtTextScale(
    tester,
    scale: scale,
    locale: const Locale('pt'),
    child: Padding(
      padding: const EdgeInsets.all(44),
      child: Column(
        children: [
          AppPasswordField(
            hint: 'At least 8 characters',
            controller: controller,
            validator: (_) => null,
          ),
        ],
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('the start sign is drawn at 18', (tester) async {
    await _pump(tester, 1.0);
    expect(tester.getSize(find.byType(BrushSign).first), const Size(18, 18));
  });

  testWidgets('Show reveals the typed text', (tester) async {
    await _pump(tester, 1.0);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isTrue,
    );
    await tester.tap(find.text('Mostrar'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isFalse,
    );
    expect(find.text('Ocultar'), findsOneWidget);
  });

  for (final scale in const [1.5, 2.0]) {
    testWidgets('the typed text keeps a usable width at ${scale}x', (
      tester,
    ) async {
      await _pump(tester, scale);
      expectNoOverflow(tester);
      expect(
        tester.getSize(find.byType(EditableText)).width,
        greaterThanOrEqualTo(80),
      );
    });
  }
}
