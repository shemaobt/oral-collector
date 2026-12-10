import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/utils/error_helpers.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_link.dart';
import 'package:oral_collector/shared/widgets/status_banner.dart';

import '../../../support/router_app.dart';
import '../../../support/text_scale.dart';

class _NoSession extends AuthNotifier {
  @override
  Future<void> restoreSession() async {}
}

typedef _Session = ({User user, String accessToken, String refreshToken});

class _Held implements AuthRepository {
  final signups = <(String, String, String?)>[];
  final answers = <Completer<_Session>>[];

  Future<_Session> _hold() {
    final answer = Completer<_Session>();
    answers.add(answer);
    return answer.future;
  }

  @override
  Future<_Session> login(String email, String password) => _hold();

  @override
  Future<_Session> signup(String email, String password, String? name) {
    signups.add((email, password, name));
    return _hold();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(rootBundle.load('assets/fonts/$file'));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('Geist', ['Geist-Medium.ttf', 'Geist-SemiBold.ttf']);
    await _loadFont('CaveatBrush', ['CaveatBrush-Regular.ttf']);
  });

  final l10n = lookupAppLocalizations(const Locale('en'));
  final createAccount = find.widgetWithText(AppButton, l10n.auth_createAccount);
  late _Held repo;

  Future<void> pumpSignup(WidgetTester tester, {Size size = kPhoneSize}) {
    repo = _Held();
    return pumpApp(
      tester,
      at: '/signup',
      size: size,
      auth: _NoSession.new,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
  }

  Future<void> signUp(WidgetTester tester) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'Marta');
    await tester.enterText(fields.at(1), 'marta@email.com');
    await tester.enterText(fields.at(2), '12345678');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pump();
  }

  for (final (size, expectedTop) in const [
    (Size(390, 844), null),
    (Size(360, 640), 150.0 + 47),
  ]) {
    testWidgets(
      'on a ${size.width}x${size.height} phone the sheet starts as low as its '
      'content allows, never higher than it did',
      (tester) async {
        tester.view.padding = const FakeViewPadding(top: 141, bottom: 102);
        addTearDown(tester.view.reset);
        await pumpSignup(tester, size: size);
        final top = tester.getTopLeft(find.byType(BackdropFilter).first).dy;

        if (expectedTop != null) {
          expect(top, expectedTop);
          return;
        }
        final last = find.widgetWithText(AppLink, l10n.auth_haveAccountSignIn);
        expect(tester.getBottomLeft(last).dy, size.height - 34 - 40);
        expect(top, greaterThan(150 + 47));
      },
    );
  }

  testWidgets('«Criar conta» asks to sign up once with the name, e-mail and '
      'password, and neither a second tap nor «Concluído» asks again', (
    tester,
  ) async {
    await pumpSignup(tester);
    await signUp(tester);

    await tester.tap(
      find.widgetWithText(AppButton, l10n.auth_creatingAccount),
      warnIfMissed: false,
    );
    await tester.showKeyboard(find.byType(EditableText).at(2));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(repo.signups, [('marta@email.com', '12345678', 'Marta')]);
  });

  testWidgets('the password hint shows until a short password takes its '
      'place with the error', (tester) async {
    await pumpSignup(tester);

    expect(find.text(l10n.auth_passwordHint), findsOne);

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'Marta');
    await tester.enterText(fields.at(1), 'marta@email.com');
    await tester.enterText(fields.at(2), '1234567');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();

    expect(find.textContaining(l10n.auth_passwordHint), findsOne);
    expect(find.text(l10n.auth_passwordTooShort), findsOne);
  });

  testWidgets('an e-mail that already has an account says so alone in the '
      'band', (tester) async {
    await pumpSignup(tester);
    await signUp(tester);
    repo.answers.single.completeError(const ConflictException());
    await tester.pumpAndSettle();

    expect(
      find.text(l10n.auth_failAccountExistsTitle, findRichText: true),
      findsOne,
    );
  });

  testWidgets('a sign-in that fails after the person went to sign-up shows '
      'no band there', (tester) async {
    await pumpSignup(tester);
    await tester.ensureVisible(find.text(l10n.auth_haveAccountSignIn));
    await tester.tap(find.text(l10n.auth_haveAccountSignIn));
    await tester.pumpAndSettle();
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'a@b.co');
    await tester.enterText(fields.at(1), 'longenough');
    await tester.tap(find.widgetWithText(AppButton, l10n.auth_signIn));
    await tester.pump();
    await tester.tap(find.widgetWithText(AppButton, l10n.auth_createAccount));
    await tester.pumpAndSettle();
    const failure = UnauthorizedException();
    repo.answers.single.completeError(failure);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(l10n.auth_signUpSubtitle), findsWidgets);
    expect(find.byType(StatusBanner), findsNothing);
    expect(find.text(friendlyErrorFor(failure, l10n)), findsNothing);
  });

  testWidgets('the back disc scrolls away with the sheet', (tester) async {
    await pumpSignup(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final disc = find.bySemanticsLabel(l10n.auth_backToSignIn);
    final top = tester.getTopLeft(disc).dy;

    await tester.drag(
      find.text(l10n.auth_signUpSubtitle),
      const Offset(0, -80),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(disc).dy, lessThan(top));
  });
}
