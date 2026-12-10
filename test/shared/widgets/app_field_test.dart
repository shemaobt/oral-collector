import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/app_field.dart';
import 'package:oral_collector/shared/widgets/app_password_field.dart';

import '../../support/text_scale.dart';

Future<void> _pump(WidgetTester tester, Widget field) async {
  await pumpAtTextScale(
    tester,
    theme: AppTheme.lightTheme,
    child: Padding(padding: const EdgeInsets.all(28), child: field),
  );
  await tester.pump();
}

double _boxLeft(WidgetTester tester) =>
    tester.getTopLeft(find.byType(InputDecorator)).dx;

double _boxBottom(WidgetTester tester) =>
    tester.getBottomLeft(find.byType(InputDecorator)).dy;

void main() {
  const hint = '8 or more';
  const wrong = 'Too short';

  group('the sentence under the box starts at the box edge', () {
    testWidgets('AppField helper', (tester) async {
      await _pump(tester, const AppField(label: 'Name', helper: hint));
      expect(tester.getTopLeft(find.text(hint)).dx, _boxLeft(tester));
    });

    testWidgets('AppField error', (tester) async {
      await _pump(tester, const AppField(label: 'Name', errorText: wrong));
      expect(tester.getTopLeft(find.text(wrong)).dx, _boxLeft(tester));
    });

    testWidgets('AppPasswordField helper', (tester) async {
      await _pump(
        tester,
        AppPasswordField(
          hint: 'Password',
          helper: hint,
          controller: TextEditingController(),
          validator: (_) => null,
        ),
      );
      expect(tester.getTopLeft(find.text(hint)).dx, _boxLeft(tester));
    });

    testWidgets('AppPasswordField error from the validator', (tester) async {
      final formKey = GlobalKey<FormState>();
      await _pump(
        tester,
        Form(
          key: formKey,
          child: AppPasswordField(
            hint: 'Password',
            helper: hint,
            controller: TextEditingController(),
            validator: (_) => wrong,
          ),
        ),
      );
      formKey.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.text(hint), findsNothing);
      expect(tester.getTopLeft(find.text(wrong)).dx, _boxLeft(tester));
    });
  });

  group('under an IntrinsicHeight', () {
    testWidgets('a helper does not throw and starts at the box edge', (
      tester,
    ) async {
      await _pump(
        tester,
        const IntrinsicHeight(
          child: AppField(label: 'Name', helper: hint),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text(hint)).dx, _boxLeft(tester));
    });

    testWidgets('an error does not throw and starts at the box edge', (
      tester,
    ) async {
      await _pump(
        tester,
        const IntrinsicHeight(
          child: AppField(label: 'Name', errorText: wrong),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text(wrong)).dx, _boxLeft(tester));
    });
  });

  testWidgets('in a right-to-left language the sentence ends at the box edge', (
    tester,
  ) async {
    await _pump(
      tester,
      const Directionality(
        textDirection: TextDirection.rtl,
        child: AppField(label: 'Name', helper: hint),
      ),
    );
    final box = tester.getTopRight(find.byType(InputDecorator)).dx;
    expect(tester.getTopRight(find.text(hint)).dx, box);
  });

  testWidgets('an error gap moves the sentence down by that much', (
    tester,
  ) async {
    await _pump(tester, const AppField(label: 'Name', errorText: wrong));
    final plain = tester.getTopLeft(find.text(wrong));
    await _pump(
      tester,
      const AppField(label: 'Name', errorText: wrong, errorGap: 6),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text(wrong)), plain + const Offset(0, 6));
  });

  testWidgets('the error takes the hint\'s slot without moving the box', (
    tester,
  ) async {
    await _pump(tester, const AppField(label: 'Name', helper: hint));
    final bottom = _boxBottom(tester);
    final textTop = tester.getTopLeft(find.text(hint)).dy;
    await _pump(tester, const AppField(label: 'Name', errorText: wrong));
    await tester.pumpAndSettle();
    expect(_boxBottom(tester), bottom);
    expect(tester.getTopLeft(find.text(wrong)).dy, textTop);
  });
}
