import 'dart:async';
import 'dart:io' show HandshakeException;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:oral_collector/features/auth/presentation/entrance_failure.dart';
import 'package:oral_collector/features/auth/presentation/forgot_password_screen.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/hand_cut_button_style.dart';

class _HeldReset implements AuthRepository {
  final asked = <String>[];
  final answers = <Completer<void>>[];

  @override
  Future<void> requestPasswordReset(String email) {
    asked.add(email);
    answers.add(Completer<void>());
    return answers.last.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _screen(AuthRepository repository) => ProviderScope(
  overrides: [authRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(
    theme: AppTheme.lightTheme,
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const ForgotPasswordScreen(),
  ),
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Finder band(String title) => find.textContaining(title, findRichText: true);
  final other = band(l10n.auth_failOtherTitle);
  final sent = find.text(l10n.auth_checkYourEmail);
  final answers = <String, (Object, Finder, Finder)>{
    'a 500': (http.Response('', 500), other, sent),
    'a network failure': (
      http.ClientException('down'),
      band(l10n.auth_failNetworkTitle),
      sent,
    ),
    'a TLS failure': (
      const HandshakeException('bad certificate'),
      band(l10n.auth_failNetworkTitle),
      sent,
    ),
    'a 200': (http.Response('{}', 200), sent, find.byType(EntranceBand)),
  };
  for (final MapEntry(key: name, value: (answer, shown, hidden))
      in answers.entries) {
    testWidgets('$name shows ${shown.describeMatch(Plurality.one)}, never '
        '${hidden.describeMatch(Plurality.one)}', (tester) async {
      final client = MockClient(
        (_) async => answer is http.Response ? answer : throw answer,
      );
      await tester.pumpWidget(_screen(AuthRepositoryImpl(client: client)));
      await tester.enterText(find.byType(EditableText), 'marta@email.com');
      await tester.tap(find.widgetWithText(AppButton, l10n.auth_sendResetLink));
      await tester.pumpAndSettle();

      expect(shown, findsOneWidget);
      expect(hidden, findsNothing);
    });
  }

  testWidgets('«Send link» asks for the link once with the typed e-mail, and '
      'neither a second tap nor «Done» asks again while the answer is '
      'awaited', (tester) async {
    final repository = _HeldReset();
    await tester.pumpWidget(_screen(repository));

    await tester.enterText(find.byType(EditableText), 'marta@email.com');
    await tester.tap(find.widgetWithText(AppButton, l10n.auth_sendResetLink));
    await tester.pump();
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(repository.asked, ['marta@email.com']);
  });

  group('«Resend» on the e-mail-sent state', () {
    Future<_HeldReset> sentScreen(WidgetTester tester) async {
      final repository = _HeldReset();
      await tester.pumpWidget(_screen(repository));
      await tester.enterText(find.byType(EditableText), 'marta@email.com');
      await tester.tap(find.widgetWithText(AppButton, l10n.auth_sendResetLink));
      await tester.pump();
      repository.answers.last.complete();
      await tester.pumpAndSettle();
      return repository;
    }

    final resend = find.widgetWithText(AppButton, l10n.auth_resendEmail);

    for (final (width, tone) in [
      (1280.0, HandCutButtonTone.quietOnCard),
      (390.0, HandCutButtonTone.quiet),
    ]) {
      testWidgets('is the $tone button at $width wide', (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await sentScreen(tester);

        expect(tester.widget<AppButton>(resend).tone, tone);
      });
    }

    testWidgets('asks again once with the same e-mail and keeps the sent '
        'state while awaited', (tester) async {
      final repository = await sentScreen(tester);

      await tester.tap(resend);
      await tester.pump();
      expect(find.byType(EditableText), findsNothing);
      expect(sent, findsOneWidget);
      expect(find.widgetWithText(AppButton, l10n.auth_sending), findsOneWidget);
      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      await tester.pump();
      expect(repository.asked, ['marta@email.com', 'marta@email.com']);

      repository.answers.last.complete();
      await tester.pumpAndSettle();
      expect(sent, findsOneWidget);
      expect(find.byType(EditableText), findsNothing);
      expect(resend, findsOneWidget);
      expect(find.byType(EntranceBand), findsNothing);
    });

    testWidgets('a failure keeps the sent state under the band, and the next '
        'try removes the band', (tester) async {
      final repository = await sentScreen(tester);

      await tester.tap(resend);
      await tester.pump();
      repository.answers.last.completeError(const NetworkException());
      await tester.pumpAndSettle();
      expect(sent, findsOneWidget);
      expect(band(l10n.auth_failNetworkTitle), findsOneWidget);
      expect(band(l10n.auth_failNetworkBody), findsOneWidget);

      await tester.tap(resend);
      await tester.pump();
      expect(find.byType(EntranceBand), findsNothing);
      expect(sent, findsOneWidget);
      expect(repository.asked, hasLength(3));
    });
  });
}
