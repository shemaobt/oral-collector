import 'dart:io' show HandshakeException;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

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
    await tester.enterText(find.byType(EditableText).at(0), '12345678');
    await tester.enterText(find.byType(EditableText).at(1), '12345678');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
  }

  final failures = <String, (Object, String)>{
    'a dead link': (http.Response('', 401), l10n.auth_invalidResetLinkMessage),
    'a 500': (http.Response('', 500), l10n.auth_failOtherTitle),
    'a network failure': (http.ClientException(''), l10n.auth_failNetworkTitle),
    'a TLS failure': (const HandshakeException(), l10n.auth_failOtherTitle),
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
