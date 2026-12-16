import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/core/l10n/localizations_delegates.dart';
import 'package:oral_collector/core/router/navigation.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/app_version/app_version_providers.dart';
import 'package:oral_collector/features/app_version/domain/store_builds.dart';
import 'package:oral_collector/features/app_version/presentation/update_notice_host.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/screen_tips/presentation/screen_tip_for.dart';
import 'package:oral_collector/features/screen_tips/presentation/seen_tips_notifier.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/settle_tips.dart';
import '../../support/text_scale.dart';

const _tip = 'Record here';
const _notice = 'There is a new version';
const _build = 2000100;

class _Recording extends RecordingSessionNotifier {
  @override
  RecordingState build() => const RecordingState(isRecording: true);

  void stop() => state = const RecordingState();
}

Future<ProviderContainer> _open(
  WidgetTester tester, {
  Future<StoreBuilds?>? answer,
  bool web = false,
  bool restored = true,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = kPhoneSize * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const Center(
          child: ScreenTipFor(
            tip: TipPlace.home,
            sign: Sign.mic,
            title: _tip,
            message: 'Tap the microphone.',
            child: SizedBox(width: 80, height: 80),
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      appBuildProvider.overrideWithValue(_build),
      isWebPlatformProvider.overrideWithValue(web),
      storeBuildsProvider.overrideWith((_) => answer ?? Future.value()),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  if (restored) await container.read(seenTipsProvider.notifier).restore();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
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
  await settleTips(tester);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows once, and never again after «Got it», also after a '
      'restart', (tester) async {
    await _open(tester);
    expect(find.text(_tip), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await settleTips(tester);
    expect(find.text(_tip), findsNothing);

    await _open(tester);
    expect(find.text(_tip), findsNothing);
  });

  testWidgets('the web shows none', (tester) async {
    await _open(tester, web: true);

    expect(find.text(_tip), findsNothing);
  });

  testWidgets('none before it is known what was already seen', (tester) async {
    await _open(tester, restored: false);

    expect(find.text(_tip), findsNothing);
  });

  testWidgets('waits for the store to answer', (tester) async {
    final answer = Completer<StoreBuilds?>();
    await _open(tester, answer: answer.future);
    expect(find.text(_tip), findsNothing);

    answer.complete(null);
    await settleTips(tester);

    expect(find.text(_tip), findsOneWidget);
  });

  testWidgets('the update notice comes first, and the tip after it closes', (
    tester,
  ) async {
    final answer = Completer<StoreBuilds?>();
    await _open(tester, answer: answer.future);

    answer.complete(const StoreBuilds(newest: _build + 1, minimum: 0));
    await settleTips(tester);
    expect(find.text(_notice), findsOneWidget);
    expect(find.text(_tip), findsNothing);

    await tester.tap(find.text('Not now'));
    await settleTips(tester);
    expect(find.text(_tip), findsOneWidget);
  });

  testWidgets('none under the screen that only leads to the store', (
    tester,
  ) async {
    await _open(
      tester,
      answer: Future.value(
        const StoreBuilds(newest: _build + 1, minimum: _build + 1),
      ),
    );

    expect(find.text(_tip), findsNothing);
  });

  testWidgets('none over a recording', (tester) async {
    final recording = _Recording();
    await _open(
      tester,
      overrides: [
        recordingSessionNotifierProvider.overrideWith(() => recording),
      ],
    );
    expect(find.text(_tip), findsNothing);

    recording.stop();
    await settleTips(tester);
    expect(find.text(_tip), findsOneWidget);
  });

  testWidgets('none over the count', (tester) async {
    await _open(
      tester,
      overrides: [countCoverProvider.overrideWith((_) => true)],
    );

    expect(find.text(_tip), findsNothing);
  });
}
