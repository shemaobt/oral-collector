import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/presentation/forgot_password_screen.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

class _HeldReset implements AuthRepository {
  final asked = <String>[];
  final answer = Completer<void>();

  @override
  Future<void> requestPasswordReset(String email) {
    asked.add(email);
    return answer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('«Send link» asks for the link once with the typed e-mail, and '
      'neither a second tap nor «Done» asks again while the answer is '
      'awaited', (tester) async {
    final repository = _HeldReset();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ForgotPasswordScreen(),
        ),
      ),
    );
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.enterText(find.byType(EditableText), 'marta@email.com');
    await tester.tap(find.widgetWithText(AppButton, l10n.auth_sendResetLink));
    await tester.pump();
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(repository.asked, ['marta@email.com']);
  });
}
