import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/core/l10n/localizations_delegates.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/app_version/app_version_providers.dart';
import 'package:oral_collector/features/app_version/data/store_listing.dart';
import 'package:oral_collector/features/app_version/domain/store_builds.dart';
import 'package:oral_collector/features/app_version/presentation/update_notice_host.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

const _title = 'There is a new version';
const _forced = 'Update to continue';
const _build = 2000100;

late _Recording _session;

class _Recording extends RecordingSessionNotifier {
  _Recording(this._initial);

  final RecordingState _initial;

  @override
  RecordingState build() => _initial;

  void stop() => state = const RecordingState();
}

Future<({GoRouter router, List<Uri> opened})> _open(
  WidgetTester tester, {
  StoreBuilds? builds,
  Future<StoreBuilds?>? answer,
  String at = '/home',
  RecordingState recording = const RecordingState(),
}) async {
  final opened = <Uri>[];
  final router = GoRouter(
    initialLocation: at,
    routes: [
      GoRoute(
        path: '/home',
        builder: (c, _) => TextButton(
          onPressed: () => c.push('/record'),
          child: const Text('Início'),
        ),
      ),
      GoRoute(path: '/record', builder: (_, _) => const Text('Gravando')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appBuildProvider.overrideWithValue(_build),
        recordingSessionNotifierProvider.overrideWith(
          () => _session = _Recording(recording),
        ),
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
  return (router: router, opened: opened);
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
    expect(find.text(_forced), findsNothing);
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

  for (final (what, live) in [
    ('in progress', const RecordingState(isRecording: true)),
    (
      'being saved',
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    ),
  ]) {
    testWidgets('a recording $what on Início waits until it stops', (
      tester,
    ) async {
      await _open(tester, builds: behind, recording: live);
      expect(find.text(_title), findsNothing);

      _session.stop();
      await tester.pumpAndSettle();

      expect(find.text(_title), findsOneWidget);
    });
  }

  testWidgets('a host gone before its frame tells nothing', (tester) async {
    final answer = Completer<StoreBuilds?>();
    await _open(tester, answer: answer.future);

    answer.complete(behind);
    await tester.idle();
    await tester.pumpWidget(const SizedBox());

    expect(tester.takeException(), isNull);
  });

  testWidgets('an unknown address tells nothing and does not break', (
    tester,
  ) async {
    await _open(tester, builds: behind, at: '/nowhere');

    expect(tester.takeException(), isNull);
    expect(find.text(_title), findsNothing);
  });

  group('below the oldest accepted build', () {
    const blocked = StoreBuilds(newest: _build + 5, minimum: _build + 1);

    testWidgets('a minimum of 0 never blocks, however old the build', (
      tester,
    ) async {
      await _open(
        tester,
        builds: const StoreBuilds(newest: 9999999, minimum: 0),
      );

      expect(find.text(_forced), findsNothing);
    });

    testWidgets('a build equal to the minimum is not blocked', (tester) async {
      await _open(
        tester,
        builds: const StoreBuilds(newest: _build, minimum: _build),
      );

      expect(find.text(_forced), findsNothing);
    });

    testWidgets('the screen takes the place of Início, without the question', (
      tester,
    ) async {
      await _open(tester, builds: blocked);

      expect(find.text(_forced), findsOneWidget);
      expect(
        find.text('This version no longer works. Your recordings stay here.'),
        findsOneWidget,
      );
      expect(find.text(_title), findsNothing);
    });

    testWidgets('its one button opens the app\'s own listing and it stays', (
      tester,
    ) async {
      final app = await _open(tester, builds: blocked);

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(app.opened, [storeListingUri(defaultTargetPlatform)]);
      expect(find.text(_forced), findsOneWidget);
    });

    testWidgets('Início under it takes no touch, focus or screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _open(tester, builds: blocked);
      expect(find.semantics.byLabel('Início'), findsNothing);
      semantics.dispose();
      final inicio = Focus.of(tester.element(find.text('Início')));

      await tester.tapAt(tester.getCenter(find.text('Início')));
      inicio.requestFocus();
      await tester.pumpAndSettle();

      expect(find.text('Gravando'), findsNothing);
      expect(inicio.hasFocus, isFalse);
      expect(find.text(_forced), findsOneWidget);
    });

    testWidgets('a change of page under it never removes it', (tester) async {
      final app = await _open(tester, builds: blocked);

      app.router.go('/record');
      await tester.pumpAndSettle();
      expect(find.text(_forced), findsOneWidget);
    });

    testWidgets('away from Início it waits, and blocks on arriving there', (
      tester,
    ) async {
      final app = await _open(tester, builds: blocked, at: '/record');
      expect(find.text(_forced), findsNothing);

      app.router.go('/home');
      await tester.pumpAndSettle();

      expect(find.text(_forced), findsOneWidget);
    });

    for (final live in [
      const RecordingState(isRecording: true),
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    ]) {
      testWidgets(
        'a recording is never covered, and is blocked once it stops',
        (tester) async {
          await _open(tester, builds: blocked, recording: live);
          expect(find.text(_forced), findsNothing);

          _session.stop();
          await tester.pumpAndSettle();

          expect(find.text(_forced), findsOneWidget);
        },
      );
    }

    testWidgets('its button stays reachable on 375x667 at 2x', (tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await _open(tester, builds: blocked);

      await tester.ensureVisible(find.text('Update'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update'));

      expect(app.opened, [storeListingUri(defaultTargetPlatform)]);
    });
  });
}
