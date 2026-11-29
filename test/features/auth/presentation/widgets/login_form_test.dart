import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/auth/presentation/widgets/login_form.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';

import '../../../../support/text_scale.dart';

void main() {
  final en = AppLocalizationsEn();

  Future<List<String>> pumpForm(
    WidgetTester tester, {
    required bool isLoading,
  }) async {
    final email = TextEditingController();
    final password = TextEditingController();
    addTearDown(email.dispose);
    addTearDown(password.dispose);
    final calls = <String>[];
    await pumpAtTextScale(
      tester,
      child: SingleChildScrollView(
        child: LoginForm(
          emailController: email,
          passwordController: password,
          onLogin: () => calls.add('login'),
          isLoading: isLoading,
          onGoToSignup: () {},
          onForgotPassword: () {},
        ),
      ),
    );
    return calls;
  }

  Future<void> pressDone(WidgetTester tester) async {
    await tester.showKeyboard(find.byType(EditableText).last);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
  }

  testWidgets('while waiting, neither the button nor Done signs in', (
    tester,
  ) async {
    final calls = await pumpForm(tester, isLoading: true);

    await tester.tap(find.text(en.auth_signingIn));
    await tester.pump();
    await pressDone(tester);

    expect(calls, isEmpty);
  });

  testWidgets('the button signs in once', (tester) async {
    final calls = await pumpForm(tester, isLoading: false);

    await tester.tap(find.text(en.auth_signIn));
    await tester.pump();

    expect(calls, ['login']);
  });

  testWidgets('Done in the password field signs in once', (tester) async {
    final calls = await pumpForm(tester, isLoading: false);

    await pressDone(tester);

    expect(calls, ['login']);
  });
}
