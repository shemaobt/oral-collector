import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/admin_data.dart';
import '../../support/refused_microphone.dart';
import '../../support/router_app.dart';

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

class SignedOut extends AuthNotifier {
  @override
  AuthState build() => const AuthState();
}

List<String> _titles(WidgetTester tester) {
  final titles = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
        titles.add((call.arguments as Map)['label'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return titles;
}

Future<void> Function(String) _opener(
  WidgetTester tester,
  void Function(String) go,
) => (address) async {
  go(address);
  await settle(tester);
};

void main() {
  Future<(List<String>, Future<void> Function(String))> boot(
    WidgetTester tester, {
    required String at,
    bool web = true,
  }) async {
    SharedPreferences.setMockInitialValues({});
    refuseMicrophone(addTearDown);
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final titles = _titles(tester);
    final app = await pumpApp(
      tester,
      at: at,
      size: const Size(1280, 800),
      auth: PlatformAdmin.new,
      overrides: [
        isWebPlatformProvider.overrideWithValue(web),
        homeNotifierProvider.overrideWith(_QuietHome.new),
        latestRecordingsProvider.overrideWithValue(const AsyncData([])),
        adminRepositoryProvider.overrideWithValue(FakeAdminData()),
      ],
    );
    return (titles, _opener(tester, app.read(routerProvider).go));
  }

  testWidgets('each screen of the menu names the tab', (tester) async {
    final (titles, open) = await boot(tester, at: '/home');
    expect(titles.last, 'Início · Oral Collector');

    for (final (address, title) in [
      ('/recordings', 'Gravações · Oral Collector'),
      ('/record', 'Gravar · Oral Collector'),
      ('/profile', 'Perfil · Oral Collector'),
      ('/admin', 'Administração · Oral Collector'),
      ('/kit', 'Oral Collector'),
    ]) {
      await open(address);
      expect(titles.last, title, reason: address);
    }
  });

  testWidgets('the sign-in screen is titled Oral Collector', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final titles = _titles(tester);
    await pumpApp(
      tester,
      at: '/login',
      auth: SignedOut.new,
      overrides: [isWebPlatformProvider.overrideWithValue(true)],
    );

    expect(titles.last, 'Oral Collector');
  });

  testWidgets('closing a pushed page gives the title back', (tester) async {
    final (titles, _) = await boot(tester, at: '/home');
    final context = tester.element(find.text('Início').first);

    GoRouter.of(context).push('/kit').ignore();
    await settle(tester);
    expect(titles.last, 'Oral Collector');

    GoRouter.of(context).pop();
    await settle(tester);
    expect(titles.last, 'Início · Oral Collector');
  });

  testWidgets('changing the language changes the title', (tester) async {
    final (titles, _) = await boot(tester, at: '/recordings');

    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    await settle(tester);

    expect(titles.last, 'Recordings · Oral Collector');
  });

  testWidgets('the phone keeps its title', (tester) async {
    final (titles, _) = await boot(tester, at: '/home', web: false);

    expect(titles, isNotEmpty);
    expect(titles, everyElement(isNot(contains('·'))));
  });
}
