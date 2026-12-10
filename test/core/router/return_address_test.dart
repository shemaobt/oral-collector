import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/recording_detail_screen.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../support/router_app.dart';

class _Session extends FakeAuthNotifier {
  _Session({bool signedIn = false}) : _signedIn = signedIn;

  final bool _signedIn;

  @override
  AuthState build() => _signedIn ? super.build() : const AuthState();

  @override
  Future<void> login(String email, String password) async =>
      state = super.build();

  void end() => state = const AuthState();
}

class _LiveLink implements AuthRepository {
  @override
  Future<bool> checkResetLink(String token) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}

  @override
  void computeTotals() {}
}

String _address(ProviderContainer app) =>
    app.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

Future<ProviderContainer> _open(
  WidgetTester tester,
  String at, {
  bool web = false,
  bool signedIn = false,
}) => pumpApp(
  tester,
  at: at,
  auth: () => _Session(signedIn: signedIn),
  overrides: [
    isWebPlatformProvider.overrideWithValue(web),
    homeNotifierProvider.overrideWith(_QuietHome.new),
    authRepositoryProvider.overrideWithValue(_LiveLink()),
  ],
);

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).first, 'a@b.c');
  await tester.enterText(find.byType(TextFormField).last, 'longenough1');
  final button = find.widgetWithText(AppButton, 'Sign In');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

String _loginFrom(String from) =>
    Uri(path: '/login', queryParameters: {'from': from}).toString();

void main() {
  for (final web in [false, true]) {
    final on = web ? 'on the web' : 'on a phone';

    testWidgets('$on, /recordings opened signed out opens after sign-in', (
      tester,
    ) async {
      final app = await _open(tester, '/recordings', web: web);
      expect(find.byType(LoginScreen), findsOne);

      await _signIn(tester);

      expect(_address(app), '/recordings');
    });

    testWidgets('$on, a recording opened signed out shows after sign-in', (
      tester,
    ) async {
      final app = await _open(tester, '/recording/$recordingId', web: web);

      await _signIn(tester);

      expect(_address(app), '/recording/$recordingId');
      expect(
        tester
            .widget<RecordingDetailScreen>(find.byType(RecordingDetailScreen))
            .recordingId,
        recordingId,
      );
    });
  }

  testWidgets('the query of the address survives the sign-in', (tester) async {
    final app = await _open(
      tester,
      '/recordings?storytellerId=s1&view=missing',
    );

    await _signIn(tester);

    expect(_address(app), '/recordings?storytellerId=s1&view=missing');
  });

  for (final from in [
    'https://example.org',
    'mailto:a@example.org',
    '//example.org',
    '/.//example.org',
    '/..//example.org',
    r'/\example.org',
    'recordings',
    '/login',
    '/signup',
    '/forgot-password',
    '/reset-password?token=t',
    '/login/',
    '/LOGIN',
    _loginFrom(_loginFrom(_loginFrom(_loginFrom('/recordings')))),
    '/?utm_source=x',
  ]) {
    testWidgets('a return address of $from leads Home', (tester) async {
      final app = await _open(tester, _loginFrom(from));

      await _signIn(tester);

      expect(_address(app), '/home');
    });
  }

  testWidgets('a plain sign-in leads Home', (tester) async {
    final app = await _open(tester, '/login');

    await _signIn(tester);

    expect(_address(app), '/home');
  });

  testWidgets('a signed-out start has a plain sign-in address', (tester) async {
    final app = await _open(tester, '/home');

    expect(_address(app), '/login');
  });

  testWidgets('the password-reset link still shows its form', (tester) async {
    final app = await _open(tester, '/reset-password?token=t');

    expect(_address(app), '/reset-password');
    expect(find.text('New password'), findsWidgets);
  });

  for (final link in ['/Reset-Password?token=t', '/RESET-PASSWORD?token=t']) {
    testWidgets('$link shows the form and drops the token', (tester) async {
      final app = await _open(tester, link);

      expect(_address(app), '/reset-password');
      expect(find.text('New password'), findsWidgets);
    });
  }

  for (final link in ['/reset-password/x?token=t', '/?utm_source=x']) {
    testWidgets('$link signed out leaves a plain sign-in', (tester) async {
      final app = await _open(tester, link);

      expect(_address(app), '/login');
    });
  }

  group('after a session ended on /recordings', () {
    Future<ProviderContainer> endSession(WidgetTester tester) async {
      final app = await _open(tester, '/recordings', signedIn: true);
      (app.read(authNotifierProvider.notifier) as _Session).end();
      await settle(tester);
      return app;
    }

    testWidgets('the next sign-in leads Home', (tester) async {
      final app = await endSession(tester);
      expect(_address(app), '/login');

      await _signIn(tester);

      expect(_address(app), '/home');
    });

    for (final back in ['/recordings', _loginFrom('/recordings')]) {
      testWidgets('going back to $back does not bring the page to the next '
          'sign-in', (tester) async {
        final app = await endSession(tester);

        app.read(routerProvider).go(back);
        await settle(tester);
        await _signIn(tester);

        expect(_address(app), '/home');
      });
    }
  });
}
