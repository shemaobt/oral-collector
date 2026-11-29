import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/features/auth/presentation/reset_password_screen.dart';
import 'package:oral_collector/features/auth/presentation/signup_screen.dart';
import 'package:oral_collector/features/auth/presentation/widgets/entrance_fields.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../../../support/text_scale.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  final pt = AppLocalizationsPt();

  group('email check', () {
    test('empty asks for the email', () {
      expect(checkEmail(pt, ''), 'Por favor, insira seu e-mail.');
    });

    test('a missing domain is invalid', () {
      expect(
        checkEmail(pt, 'marta@email'),
        'Por favor, insira um e-mail válido.',
      );
      expect(checkEmail(pt, 'marta@'), 'Por favor, insira um e-mail válido.');
    });

    test('a full address passes', () {
      expect(checkEmail(pt, 'marta@email.com'), isNull);
    });
  });

  group('password check', () {
    test('empty asks for the password', () {
      expect(checkPassword(pt, ''), 'Por favor, insira sua senha.');
    });

    test('7 characters are too short', () {
      expect(checkPassword(pt, '1234567'), 'Pelo menos 8 caracteres.');
    });

    test('8 characters pass', () {
      expect(checkPassword(pt, '12345678'), isNull);
    });
  });

  final screens = <String, (Widget, List<String>, Finder)>{
    'sign-in': (
      const LoginScreen(),
      ['marta@email.com', '1234567'],
      find.text(AppLocalizationsEn().auth_signIn),
    ),
    'sign-up': (
      const SignupScreen(),
      ['Marta', 'marta@email.com', '1234567'],
      find.widgetWithText(AppButton, AppLocalizationsEn().auth_createAccount),
    ),
    'new password': (
      const ResetPasswordScreen(token: 'tok'),
      ['1234567'],
      find.text(AppLocalizationsEn().auth_resetPasswordButton),
    ),
  };

  for (final MapEntry(key: name, value: (screen, texts, submit))
      in screens.entries) {
    testWidgets('$name with a 7-character password asks no server', (
      tester,
    ) async {
      final repo = _MockAuthRepository();
      await pumpAtTextScale(
        tester,
        child: screen,
        size: const Size(480, 1000),
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
      );
      await tester.pump();

      for (var i = 0; i < texts.length; i++) {
        await tester.enterText(find.byType(TextFormField).at(i), texts[i]);
      }
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();

      verifyZeroInteractions(repo);
    });
  }
}
