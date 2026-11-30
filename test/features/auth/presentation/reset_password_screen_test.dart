import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../../support/router_app.dart';

class _NoSession extends AuthNotifier {
  @override
  Future<void> restoreSession() async {}
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final changed = find.text(l10n.auth_resetSuccess);

  Future<void> save(WidgetTester tester, MockClientHandler server) async {
    final repository = AuthRepositoryImpl(client: MockClient(server));
    await pumpApp(
      tester,
      at: '/reset-password?token=abc',
      auth: _NoSession.new,
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    await tester.enterText(find.byType(EditableText), '12345678');
    await tester.tap(find.text(l10n.auth_resetPasswordButton));
    await tester.pump();
  }

  testWidgets('«Save password» asks to reset once with the token and the '
      'password, reads «Saving…» switched off while waiting, ignores a second tap and '
      '«Done», and then '
      'shows the password changed', (tester) async {
    final asked = <Object?>[];
    final answer = Completer<http.Response>();
    await save(tester, (request) {
      asked.add(jsonDecode(request.body));
      return answer.future;
    });
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(asked, [
      {'token': 'abc', 'password': '12345678'},
    ]);
    expect(
      tester.widget<AppButton>(find.byType(AppButton)),
      isA<AppButton>()
          .having((b) => b.label, 'label', l10n.auth_saving)
          .having((b) => b.onPressed, 'onPressed', isNull),
    );

    answer.complete(http.Response('{}', 200));
    await tester.pumpAndSettle();

    expect(changed, findsOne);
  });

  testWidgets('a link without a token names its sign for a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, at: '/reset-password', auth: _NoSession.new);

    expect(find.bySemanticsLabel(l10n.auth_deadLinkSign), findsOne);
    semantics.dispose();
  });

  final failures = <String, (Object, String)>{
    'a dead link': (http.Response('', 401), l10n.auth_invalidResetLink),
    'a 500': (http.Response('', 500), l10n.auth_failOtherTitle),
    'a network failure': (http.ClientException(''), l10n.auth_failNetworkTitle),
    'a TLS failure': (const HandshakeException(), l10n.auth_failNetworkTitle),
  };
  for (final MapEntry(key: name, value: (answer, title)) in failures.entries) {
    testWidgets('$name shows the band, never the password changed', (t) async {
      await save(
        t,
        (_) async => answer is http.Response ? answer : throw answer,
      );
      await t.pumpAndSettle();

      expect(find.textContaining(title, findRichText: true), findsOne);
      expect(
        find.textContaining(l10n.auth_failCredentialsTitle, findRichText: true),
        findsNothing,
      );
      expect(changed, findsNothing);
    });
  }
}
