import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_tile.dart';
import 'package:oral_collector/shared/widgets/arrive.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../../support/router_app.dart';

class _NoSession extends AuthNotifier {
  @override
  Future<void> restoreSession() async {}
}

typedef _Answer = FutureOr<http.Response> Function();

class _Server {
  _Server({required this.check, this.reset});

  final _Answer check;
  final _Answer? reset;
  final checks = <Object?>[];
  final resets = <Object?>[];

  Future<http.Response> handle(http.Request request) async {
    final body = jsonDecode(request.body);
    if (request.url.path.endsWith('/validate')) {
      checks.add(body);
      return check();
    }
    resets.add(body);
    return (reset ?? () => http.Response('{}', 200))();
  }
}

http.Response _valid(bool valid) =>
    http.Response(jsonEncode({'valid': valid}), 200);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final changed = find.text(l10n.auth_resetSuccess);
  final dead = find.text(l10n.auth_invalidResetLink);
  final form = find.byType(EditableText);
  const resetAsked = {'token': 'abc', 'password': '12345678'};

  Future<ProviderContainer> open(
    WidgetTester tester,
    _Server server, {
    String at = '/reset-password?token=abc',
  }) => pumpApp(
    tester,
    at: at,
    auth: _NoSession.new,
    overrides: [
      authRepositoryProvider.overrideWithValue(
        AuthRepositoryImpl(client: MockClient(server.handle)),
      ),
    ],
  );

  Future<void> save(WidgetTester tester) async {
    await tester.enterText(form, '12345678');
    await tester.tap(find.text(l10n.auth_resetPasswordButton));
    await tester.pump();
  }

  testWidgets('«Save password» asks to reset once with the token and the '
      'password, reads «Saving…» switched off while waiting, ignores a second tap and '
      '«Done», and then '
      'shows the password changed', (tester) async {
    final answer = Completer<http.Response>();
    final server = _Server(
      check: () => _valid(true),
      reset: () => answer.future,
    );
    await open(tester, server);
    await save(tester);
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(server.resets, [resetAsked]);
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

  testWidgets('a 7-character password asks no reset', (tester) async {
    final server = _Server(check: () => _valid(true));
    await open(tester, server);
    await tester.enterText(form, '1234567');
    await tester.tap(find.text(l10n.auth_resetPasswordButton));
    await tester.pumpAndSettle();

    expect(server.resets, isEmpty);
  });

  testWidgets('opened with a token, the link is checked once, and while the '
      'answer is awaited the form shows and saves', (tester) async {
    final answer = Completer<http.Response>();
    final server = _Server(check: () => answer.future);
    await open(tester, server);

    expect(server.checks, [
      {'token': 'abc'},
    ]);
    expect(form, findsOne);
    await save(tester);
    await tester.pumpAndSettle();

    expect(server.resets, [resetAsked]);
    expect(changed, findsOne);
    answer.complete(_valid(false));
    await tester.pumpAndSettle();
    expect(changed, findsOne);
    expect(server.checks, hasLength(1));
  });

  testWidgets('opened without a token, nothing is asked and the dead link '
      'names its sign for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    final server = _Server(check: () => _valid(true));
    await open(tester, server, at: '/reset-password');

    expect(server.checks, isEmpty);
    expect(dead, findsOne);
    expect(find.bySemanticsLabel(l10n.auth_deadLinkSign), findsOne);
    semantics.dispose();
  });

  final checks = <String, (_Answer, bool)>{
    'a dead link': (() => _valid(false), true),
    'a good link': (() => _valid(true), false),
    'a 500': (() => http.Response('', 500), false),
    'no connection': (() => throw http.ClientException(''), false),
    'a TLS failure': (() => throw const HandshakeException(), false),
    'a timeout': (() => Completer<http.Response>().future, false),
  };
  for (final MapEntry(key: name, value: (answer, isDead)) in checks.entries) {
    testWidgets(
      isDead
          ? 'a check that finds $name puts the dead link in place of the form'
          : 'a check that finds $name keeps the form, and it still saves',
      (tester) async {
        final server = _Server(check: answer);
        await open(tester, server);
        await tester.pump(const Duration(seconds: 31));
        await tester.pumpAndSettle();

        if (isDead) {
          expect(dead, findsOne);
          expect(form, findsNothing);
          return;
        }
        expect(dead, findsNothing);
        await save(tester);
        await tester.pumpAndSettle();
        expect(server.resets, [resetAsked]);
        expect(changed, findsOne);
      },
    );
  }

  final lateChecks = <String, (bool, int)>{
    'while the save is in flight': (true, 200),
    'after the save succeeded': (false, 200),
    'after the save found the link dead': (false, 401),
  };
  for (final late in [false, true]) {
    for (final MapEntry(key: moment, value: (checkFirst, resetStatus))
        in lateChecks.entries) {
      testWidgets('a check answering valid: $late $moment changes nothing', (
        tester,
      ) async {
        final check = Completer<http.Response>();
        final reset = Completer<http.Response>();
        final server = _Server(
          check: () => check.future,
          reset: () => reset.future,
        );
        await open(tester, server);
        await save(tester);

        if (checkFirst) {
          check.complete(_valid(late));
          await tester.pump();
          expect(form, findsOne);
          expect(dead, findsNothing);
        }
        reset.complete(http.Response('{}', resetStatus));
        await tester.pumpAndSettle();
        if (!checkFirst) {
          check.complete(_valid(late));
          await tester.pumpAndSettle();
        }

        expect(dead, resetStatus == 401 ? findsOne : findsNothing);
        expect(changed, resetStatus == 200 ? findsOne : findsNothing);
      });
    }
  }

  testWidgets('a link found dead by «Save password» puts the dead link in '
      'place of the form', (tester) async {
    final server = _Server(
      check: () => _valid(true),
      reset: () => http.Response('', 401),
    );
    await open(tester, server);
    await save(tester);
    await tester.pumpAndSettle();

    expect(dead, findsOne);
    expect(form, findsNothing);
    expect(changed, findsNothing);
  });

  testWidgets('the router drops the token from its location without a new '
      'history entry, also after a rebuild, and the screen still sends it', (
    tester,
  ) async {
    final replaces = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method == 'routeInformationUpdated') {
        replaces.add((call.arguments as Map)['replace']);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.navigation, null),
    );
    final answer = Completer<http.Response>();
    final server = _Server(check: () => answer.future);
    final container = await open(tester, server);
    final router = container.read(routerProvider);
    String location() => router.routeInformationProvider.value.uri.toString();

    expect(form, findsOne);
    expect(location(), '/reset-password');
    router.refresh();
    await tester.pumpAndSettle();
    answer.complete(_valid(true));
    await tester.pumpAndSettle();
    expect(location(), '/reset-password');
    expect(replaces, allOf(isNotEmpty, everyElement(isTrue)));

    await save(tester);
    await tester.pumpAndSettle();
    expect(server.checks, [
      {'token': 'abc'},
    ]);
    expect(server.resets, [resetAsked]);
  });

  final failures = <String, (Object, String)>{
    'a 500': (http.Response('', 500), l10n.auth_failOtherTitle),
    'a network failure': (http.ClientException(''), l10n.auth_failNetworkTitle),
    'a TLS failure': (const HandshakeException(), l10n.auth_failNetworkTitle),
  };
  for (final MapEntry(key: name, value: (answer, title)) in failures.entries) {
    testWidgets('$name shows the band, never the password changed', (t) async {
      final server = _Server(
        check: () => _valid(true),
        reset: () => answer is http.Response ? answer : throw answer,
      );
      await open(t, server);
      await save(t);
      await t.pumpAndSettle();

      expect(find.textContaining(title, findRichText: true), findsOne);
      expect(
        find.textContaining(l10n.auth_failCredentialsTitle, findRichText: true),
        findsNothing,
      );
      expect(changed, findsNothing);
    });
  }

  group('on a wide window', () {
    Future<void> widen(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
    }

    testWidgets('the new-password card holds the lock disc', (tester) async {
      await open(tester, _Server(check: () => _valid(true)));
      await widen(tester);

      expect(
        find.descendant(
          of: find.descendant(
            of: find.byType(AppTile),
            matching: find.byType(AppDisc),
          ),
          matching: find.byWidgetPredicate(
            (w) => w is BrushSign && w.sign == Sign.lock,
          ),
        ),
        findsOne,
      );
    });

    testWidgets('the dead link arrives in the card', (tester) async {
      final server = _Server(
        check: () => _valid(true),
        reset: () => http.Response('', 401),
      );
      await open(tester, server);
      await widen(tester);
      expect(
        find.descendant(
          of: find.byType(AppTile),
          matching: find.byType(Arrive),
        ),
        findsNothing,
      );
      await save(tester);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppTile),
          matching: find.byType(Arrive),
        ),
        findsOne,
      );
      expect(dead, findsOne);
    });
  });
}
