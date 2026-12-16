import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/core/l10n/localizations_delegates.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/app_version/app_version_providers.dart';
import 'package:oral_collector/features/app_version/domain/store_builds.dart';
import 'package:oral_collector/features/app_version/presentation/update_notice_host.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

const _title = 'There is a new version';
const _build = 2000100;

class _Opening {
  _Opening(this.router, this.opened);

  final GoRouter router;
  final List<Uri> opened;
}

Future<_Opening> _open(
  WidgetTester tester, {
  StoreBuilds? builds,
  Future<StoreBuilds?>? answer,
  String at = '/home',
}) async {
  final opened = <Uri>[];
  final router = GoRouter(
    initialLocation: at,
    routes: [
      GoRoute(path: '/home', builder: (_, _) => const Text('Início')),
      GoRoute(path: '/record', builder: (_, _) => const Text('Gravando')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appBuildProvider.overrideWithValue(_build),
        storeBuildsProvider.overrideWith((_) => answer ?? Future.value(builds)),
        openStoreListingProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        builder: (context, child) =>
            UpdateNoticeHost(router: router, child: child!),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Opening(router, opened);
}

void main() {
  const behind = StoreBuilds(newest: _build + 1, minimum: 0);

  testWidgets('a build below the newest is told once Início is on screen', (
    tester,
  ) async {
    await _open(tester, builds: behind);

    expect(find.text(_title), findsOneWidget);
    expect(
      find.text('It is already in the store. Your recordings stay here.'),
      findsOneWidget,
    );
  });

  testWidgets('a build equal to the newest is told nothing', (tester) async {
    await _open(tester, builds: const StoreBuilds(newest: _build, minimum: 0));

    expect(find.text(_title), findsNothing);
  });

  testWidgets('no answer tells nothing', (tester) async {
    await _open(tester, builds: null);

    expect(find.text(_title), findsNothing);
  });

  testWidgets('away from Início it waits, and shows on arriving there', (
    tester,
  ) async {
    final app = await _open(tester, builds: behind, at: '/record');
    expect(find.text(_title), findsNothing);

    app.router.go('/home');
    await tester.pumpAndSettle();

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('«Not now» closes it for the rest of this opening', (
    tester,
  ) async {
    final app = await _open(tester, builds: behind);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);

    app.router.go('/record');
    await tester.pumpAndSettle();
    app.router.go('/home');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text(_title), findsNothing);
  });

  testWidgets(
    'a page pushed over Início keeps it waiting until Início is back',
    (tester) async {
      final answer = Completer<StoreBuilds?>();
      final app = await _open(tester, answer: answer.future);

      unawaited(app.router.push('/record'));
      await tester.pumpAndSettle();
      answer.complete(behind);
      await tester.pumpAndSettle();
      expect(find.text('Gravando'), findsOneWidget);
      expect(find.text(_title), findsNothing);

      app.router.pop();
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
    },
  );

  testWidgets('a sheet open on Início is never covered', (tester) async {
    final answer = Completer<StoreBuilds?>();
    final app = await _open(tester, answer: answer.future);

    unawaited(
      showModalBottomSheet<void>(
        context: app.router.routerDelegate.navigatorKey.currentContext!,
        builder: (_) => const Text('Form'),
      ),
    );
    await tester.pumpAndSettle();
    answer.complete(behind);
    await tester.pumpAndSettle();

    expect(find.text('Form'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });
}
