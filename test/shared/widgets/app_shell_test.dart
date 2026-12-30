import 'dart:async';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/home/presentation/home_screen.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_notifier.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_state.dart';
import 'package:oral_collector/features/profile/presentation/profile_screen.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/data/services/recovery_disk.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/presentation/file_import_screen.dart';
import 'package:oral_collector/features/recording/presentation/microphone_blocked_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_form.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/edit_recording_details_sheet.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_sheet.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_step.dart';
import 'package:oral_collector/features/screen_tips/presentation/seen_tips_notifier.dart';
import 'package:oral_collector/features/sync/data/services/unowned_pending_claim.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_mark.dart';
import 'package:oral_collector/shared/widgets/app_shell.dart';
import 'package:oral_collector/shared/widgets/app_shell/floating_nav_bar.dart';
import 'package:oral_collector/shared/widgets/app_shell/web_sidebar.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/hand_cut_rect.dart';
import 'package:oral_collector/shared/widgets/pressable.dart';
import 'package:oral_collector/shared/widgets/recording_countdown.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';
import 'package:oral_collector/shared/widgets/screen_tip/screen_tip_layer.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/notice_fill.dart';
import '../../support/pump_until.dart';
import '../../support/refused_microphone.dart';
import '../../support/reported_sessions.dart';
import '../../support/router_app.dart';
import '../../support/settle_tips.dart';
import '../../support/system_back.dart';

class _FakeRecordingSessionNotifier extends RecordingSessionNotifier {
  _FakeRecordingSessionNotifier(this._initial);
  final RecordingState _initial;
  int _discardCallCount = 0;

  @override
  RecordingState build() => _initial;

  @override
  Future<Discarded?> discardRecording() async {
    _discardCallCount++;
    state = const RecordingState();
    return (sessionId: 'sess-1', newPart: _newPart);
  }

  bool _newPart = false;
  final _newPartGivenBack = <String>[];
  int _refusals = 0;
  Exception? _throws;

  bool _gives() => _refusals-- <= 0;

  @override
  Future<bool> giveBackNewPart(String sessionId) async {
    _newPartGivenBack.add(sessionId);
    if (_throws case final error?) throw error;
    return _gives();
  }

  @override
  Future<GivenBack> giveBackDiscarded(String sessionId) async => (
    form: _gives()
        ? RecordingResult(
            filePath: '/docs/recording_$sessionId.m4a',
            durationSeconds: 192,
            sessionId: sessionId,
          )
        : null,
    keptForLater: false,
  );

  void stopFromOutside(RecordingResult result) =>
      state = RecordingState(autoStoppedResult: result);

  @override
  Future<bool> startRecording(
    String genreId,
    String subcategoryId, {
    String? projectId,
    String? genreName,
    String? subcategoryName,
    bool Function()? stillWanted,
  }) async {
    state = const RecordingState(isRecording: true, sessionId: 'second');
    return true;
  }
}

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(this._initial);
  final AuthState _initial;
  int _logoutCallCount = 0;

  @override
  AuthState build() => _initial;

  @override
  Future<void> logout() async {
    _logoutCallCount++;
    state = const AuthState();
  }
}

class _FakeInviteNotifier extends InviteNotifier {
  @override
  InviteState build() => const InviteState();

  @override
  Future<void> fetchInvites() async {}
}

class _FakeRoleNotifier extends RoleNotifier {
  @override
  RoleState build() => const RoleState();
}

const _testUser = User(
  id: 'u1',
  email: 'test@example.com',
  displayName: 'Test User',
  isPlatformAdmin: false,
);

class _Projects extends ProjectNotifier {
  _Projects(this._active);
  final Project? _active;

  @override
  ProjectState build() => ProjectState(activeProject: _active);

  @override
  Future<void> fetchProjects() async {}
}

class _Listing extends Fake implements RecoveryCoordinator {
  @override
  Future<void> refresh() async {}
}

class _Recorder extends Mock implements AudioRecorder {}

class _Medium extends NoiseSensitivityNotifier {
  @override
  Future<NoiseSensitivity> build() async => NoiseSensitivity.medium;
}

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

const _roomy = StorageCheck(
  severity: PreStartSeverity.ok,
  freeBytes: 1 << 40,
  estimatedSeconds: 1 << 20,
);

const _tight = StorageCheck(
  severity: PreStartSeverity.warn,
  freeBytes: 100 << 20,
  estimatedSeconds: 240,
);

const _full = StorageCheck(
  severity: PreStartSeverity.refuse,
  freeBytes: 10 << 20,
  estimatedSeconds: 0,
);

_Storage _answering(StorageCheck<PreStartSeverity> check) =>
    _Storage(Completer()..complete(check));

class _Storage extends StorageGuard {
  _Storage([Completer<StorageCheck<PreStartSeverity>>? held])
    : answer = held ?? (Completer()..complete(_roomy));

  final Completer<StorageCheck<PreStartSeverity>> answer;

  @override
  Future<StorageCheck<PreStartSeverity>> checkBeforeStart() => answer.future;
}

const _project = Project(id: 'p1', name: 'Kwanga stories', languageId: 'l1');

const _idle = RecordingState();

const _finishFirst = "You're recording. Finish first.";

class _Loaded extends FakeApi {
  @override
  Future<ServerRecording> getRecording(String id) async => ServerRecording(
    id: recordingId,
    projectId: serverRecording.projectId,
    genreId: serverRecording.genreId,
    userId: 'u1',
    title: serverRecording.title,
    durationSeconds: serverRecording.durationSeconds,
    fileSizeBytes: serverRecording.fileSizeBytes,
    format: serverRecording.format,
    uploadStatus: serverRecording.uploadStatus,
    cleaningStatus: serverRecording.cleaningStatus,
    recordedAt: serverRecording.recordedAt,
  );
}

class _CountingSync extends OnlineSync {
  int _sent = 0;

  @override
  SyncState build() => const SyncState(isOnline: true, pendingCount: 1);

  @override
  Future<void> syncAll() async => _sent++;
}

class _Unsent extends FakeLocal {
  _Unsent(this._count);
  final int _count;

  @override
  Future<int> countUnsentOf(String userId) async => _count;
}

class _NothingKept extends FakeLocal {
  @override
  Future<List<LocalRecording>> getAllLocalRecordings() async => const [];
}

Widget _harness({
  required RecordingState recordingState,
  RecordingResult? pendingDecision,
  required GoRouter router,
  Project? activeProject = _project,
  bool web = false,
  List<Override> alsoOverride = const [],
}) {
  return ProviderScope(
    overrides: [
      syncNotifierProvider.overrideWith(OnlineSync.new),
      ...alsoOverride,
      isWebPlatformProvider.overrideWithValue(web),
      recordingSessionNotifierProvider.overrideWith(
        () => _FakeRecordingSessionNotifier(recordingState),
      ),
      pendingRecordingDecisionProvider.overrideWith((_) => pendingDecision),
      inviteNotifierProvider.overrideWith(_FakeInviteNotifier.new),
      roleNotifierProvider.overrideWith(_FakeRoleNotifier.new),
      projectNotifierProvider.overrideWith(() => _Projects(activeProject)),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ),
  );
}

GoRouter _buildRouter({Map<String, WidgetBuilder> screens = const {}}) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          for (final name in ['home', 'record', 'recordings'])
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/$name',
                  builder: (context, _) =>
                      screens['/$name']?.call(context) ??
                      Scaffold(
                        key: ValueKey('$name-screen'),
                        body: Center(child: Text('$name page')),
                      ),
                ),
              ],
            ),
        ],
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const Scaffold(
          key: ValueKey('profile-screen'),
          body: Center(child: Text('profile page')),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const Scaffold(
          key: ValueKey('login-screen'),
          body: Center(child: Text('login page')),
        ),
      ),
    ],
  );
}

Future<void> _pumpShell(
  WidgetTester tester, {
  required _FakeRecordingSessionNotifier rec,
  required _FakeAuthNotifier auth,
  Project? activeProject = _project,
  int unsent = 0,
  bool web = false,
  GoRouter? router,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(1280, 810);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        syncNotifierProvider.overrideWith(OnlineSync.new),
        recordingSessionNotifierProvider.overrideWith(() => rec),
        isWebPlatformProvider.overrideWithValue(web),
        authNotifierProvider.overrideWith(() => auth),
        inviteNotifierProvider.overrideWith(_FakeInviteNotifier.new),
        roleNotifierProvider.overrideWith(_FakeRoleNotifier.new),
        projectNotifierProvider.overrideWith(() => _Projects(activeProject)),
        localRecordingRepositoryProvider.overrideWithValue(_Unsent(unsent)),
      ],
      child: MaterialApp.router(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router ?? _buildRouter(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpAtTextScale(
  WidgetTester tester, {
  required Size size,
  required double scale,
  GoRouter? router,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        syncNotifierProvider.overrideWith(OnlineSync.new),
        recordingSessionNotifierProvider.overrideWith(
          () => _FakeRecordingSessionNotifier(const RecordingState()),
        ),
        authNotifierProvider.overrideWith(
          () => _FakeAuthNotifier(const AuthState(currentUser: _testUser)),
        ),
        pendingRecordingDecisionProvider.overrideWith((_) => null),
        inviteNotifierProvider.overrideWith(_FakeInviteNotifier.new),
        roleNotifierProvider.overrideWith(_FakeRoleNotifier.new),
        projectNotifierProvider.overrideWith(() => _Projects(_project)),
      ],
      child: MaterialApp.router(
        routerConfig: router ?? _buildRouter(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('text-scale resilience (ENG-178)', () {
    for (final scale in const [1.0, 1.3, 2.0]) {
      testWidgets('mobile bottom nav has no overflow at ${scale}x', (
        tester,
      ) async {
        await _pumpAtTextScale(
          tester,
          size: const Size(400, 800),
          scale: scale,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('wide sidebar has no overflow at ${scale}x', (tester) async {
        await _pumpAtTextScale(
          tester,
          size: const Size(1024, 800),
          scale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('record tab stays reachable in bottom nav at 2.0x', (
      tester,
    ) async {
      await _pumpAtTextScale(tester, size: const Size(400, 800), scale: 2.0);
      expect(find.bySemanticsLabel('Record tab'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('the pill never sits behind a system bar with buttons (ENG-3036)', () {
    MediaQueryData media(double inset, {required double sideGesture}) =>
        MediaQueryData(
          viewPadding: EdgeInsets.only(bottom: inset),
          systemGestureInsets: EdgeInsets.symmetric(horizontal: sideGesture),
        );

    for (final (name, inset, side, gap) in [
      ('home indicator', 34.0, 0.0, 24.0),
      ('no inset', 0.0, 0.0, 24.0),
      ('gesture bar', 48.0, 24.0, 38.0),
      ('three buttons', 48.0, 0.0, 72.0),
    ]) {
      testWidgets('$name leaves $gap dp under the pill', (tester) async {
        debugDefaultTargetPlatformOverride = name == 'home indicator'
            ? TargetPlatform.iOS
            : TargetPlatform.android;
        final result = FloatingNavBar.bottomGap(
          media(inset, sideGesture: side),
        );
        debugDefaultTargetPlatformOverride = null;
        expect(result, gap);
      });
    }
  });

  group('under the shell, the end of a screen clears the pill (ENG-3036)', () {
    testWidgets('«Salvar» of «Editar detalhes» is not under the pill', (
      tester,
    ) async {
      Widget opener(BuildContext context) => Scaffold(
        body: TextButton(
          onPressed: () => showEditRecordingDetailsSheet(
            context,
            initialTitle: 'Name',
            initialDescription: 'About',
            projectId: 'p1',
            onSave: (_) async => RecordingMutationResult.success,
          ),
          child: const Text('Open'),
        ),
      );
      await _pumpAtTextScale(
        tester,
        size: const Size(400, 800),
        scale: 1.0,
        router: _buildRouter(screens: {'/home': opener}),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      for (final at in [const Alignment(0, -0.9), const Alignment(0, 0.9)]) {
        expect(find.byType(AppButton).hitTestable(at: at), findsOneWidget);
      }
      expect(
        tester.getBottomLeft(find.byType(AppButton)).dy,
        lessThanOrEqualTo(800),
      );
    });

    Widget list(BuildContext context) => Scaffold(
      body: ListView(
        padding: EdgeInsets.only(bottom: AppShell.scrollPaddingFor(context)),
        children: [
          for (var i = 0; i < 30; i++)
            SizedBox(height: 60, child: Text('row $i')),
        ],
      ),
    );
    final screens = <String, WidgetBuilder>{'/home': list};

    for (final (path, last) in [('/home', find.text('row 29'))]) {
      testWidgets(
        'three buttons: the last control of $path ends above the pill',
        variant: TargetPlatformVariant.only(TargetPlatform.android),
        (tester) async {
          tester.view.viewPadding = const FakeViewPadding(bottom: 48);
          tester.view.padding = const FakeViewPadding(bottom: 48);
          tester.view.systemGestureInsets = FakeViewPadding.zero;
          await _pumpAtTextScale(
            tester,
            size: const Size(400, 800),
            scale: 1.0,
            router: _buildRouter(screens: screens)..go(path),
          );
          await tester.drag(
            find.byType(Scrollable).last,
            const Offset(0, -2000),
          );
          await tester.pumpAndSettle();

          final pillTop =
              tester.getTopLeft(find.byType(FloatingNavBar)).dy +
              FloatingNavBar.discOverhang;
          expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(pillTop));
        },
      );
    }
  });

  group('the places a screen reader can open (ENG-3035)', () {
    testWidgets('the phone bar has three places, each one tappable', (
      tester,
    ) async {
      await _pumpAtTextScale(tester, size: const Size(400, 800), scale: 1.0);
      for (final place in ['Home tab', 'Record tab', 'Recordings tab']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(place)),
          containsSemantics(isButton: true, hasTapAction: true),
          reason: place,
        );
      }
      expect(find.bySemanticsLabel(RegExp('Projects|Profile')), findsNothing);
    });

    testWidgets('the first tip points at the record disc, on Início only', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final router = _buildRouter();
      await tester.pumpWidget(
        _harness(recordingState: const RecordingState(), router: router),
      );
      router.go('/recordings');
      await tester.pumpAndSettle();
      final app = ProviderScope.containerOf(
        tester.element(find.text('recordings page')),
      );
      await app.read(seenTipsProvider.notifier).restore();
      await tester.pumpAndSettle();
      expect(find.text('Record here'), findsNothing);

      router.go('/home');
      await settleTips(tester);

      expect(find.text('Record here'), findsOneWidget);
      expect(
        tester.widget<ScreenTipLayer>(find.byType(ScreenTipLayer)).target,
        tester.getRect(
          find.descendant(
            of: find.byType(FloatingNavBar),
            matching: find.byType(RoundButton),
          ),
        ),
      );
    });

    testWidgets('no tip on the record disc with no project chosen', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        _harness(
          recordingState: const RecordingState(),
          router: _buildRouter(),
          activeProject: null,
        ),
      );
      await tester.pumpAndSettle();
      await ProviderScope.containerOf(
        tester.element(find.text('home page')),
      ).read(seenTipsProvider.notifier).restore();
      await settleTips(tester);

      expect(find.text('Record here'), findsNothing);
    });

    testWidgets('the record disc stands 17 px above the pill middle line', (
      tester,
    ) async {
      await _pumpAtTextScale(tester, size: const Size(400, 800), scale: 1.0);
      final disc = tester.getRect(find.bySemanticsLabel('Record tab'));
      final pill = tester.getRect(
        find.descendant(
          of: find.byType(FloatingNavBar),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).boxShadow != null,
          ),
        ),
      );
      expect(pill.center.dy - disc.center.dy, closeTo(17, 0.5));
    });

    testWidgets('in Arabic the card keeps 16 px from the right edge', (
      tester,
    ) async {
      await _pumpAtTextScale(
        tester,
        size: const Size(1280, 810),
        scale: 1.0,
        locale: const Locale('ar'),
      );
      final card = find.descendant(
        of: find.byType(WebSidebar),
        matching: find.byType(Container),
      );

      expect(tester.getRect(card.first).right, 1280 - 16);
    });

    group('the menu mark (ENG-3578)', () {
      Future<void> pumpMenu(WidgetTester tester, ThemeData theme) => _pumpShell(
        tester,
        rec: _FakeRecordingSessionNotifier(const RecordingState()),
        auth: _FakeAuthNotifier(const AuthState(currentUser: _testUser)),
        theme: theme,
      );

      Finder markFilter() => find.descendant(
        of: find.byType(AppMark),
        matching: find.byType(ColorFiltered),
      );

      testWidgets('in dark it is the cream of the entrance', (tester) async {
        await pumpMenu(tester, AppTheme.darkTheme);

        final filter = tester.widget<ColorFiltered>(markFilter());
        expect(
          filter.colorFilter,
          const ColorFilter.mode(AppColors.darkForeground, BlendMode.srcIn),
        );
      });

      testWidgets('in light it is the coloured picture', (tester) async {
        await pumpMenu(tester, AppTheme.lightTheme);

        expect(find.byType(AppMark), findsOneWidget);
        expect(markFilter(), findsNothing);
      });
    });

    testWidgets('a web menu row under the mouse paints no grey', (
      tester,
    ) async {
      await _pumpAtTextScale(tester, size: const Size(1280, 810), scale: 1.0);
      final row = tester.getCenter(find.text('Recordings'));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: row);
      await tester.pumpAndSettle();

      final ink = tester.renderObject(
        find.descendant(
          of: find.ancestor(
            of: find.text('Recordings'),
            matching: find.byType(Pressable),
          ),
          matching: find.byType(Material),
        ),
      );
      final grey = Theme.of(tester.element(find.text('Recordings'))).hoverColor;
      expect(ink, isNot(paints..rect(color: grey)));
      await mouse.removePointer();
    });

    testWidgets(
      'the web menu has Home and Recordings as rows, Record as a button',
      (tester) async {
        await _pumpAtTextScale(tester, size: const Size(1024, 800), scale: 1.0);
        final menu = find.byType(WebSidebar);
        expect(
          find.descendant(of: menu, matching: find.byType(AppButton)),
          findsOneWidget,
        );
        for (final row in ['Home', 'Recordings']) {
          final found = find.descendant(of: menu, matching: find.text(row));
          expect(found, findsOneWidget, reason: row);
        }
        for (final gone in ['Projects', 'Profile']) {
          expect(
            find.descendant(of: menu, matching: find.text(gone)),
            findsNothing,
            reason: gone,
          );
        }
      },
    );
  });

  testWidgets(
    'the record action a screen calls says to wait while finalizing',
    (tester) async {
      await tester.pumpWidget(
        _harness(
          recordingState: const RecordingState(
            finalizationStage: FinalizationStage.compressingAudio,
          ),
          router: _buildRouter(),
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(AppShell)),
      );
      unawaited(container.read(recordTabActionProvider)!());
      await tester.pump();

      expect(find.text('Saving the recording. Wait a moment.'), findsOneWidget);
      expect(find.text('record page'), findsNothing);
    },
  );

  testWidgets(
    'tapping a tab while finalizing shows snackbar and does not navigate',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final router = _buildRouter();
      await tester.pumpWidget(
        _harness(
          recordingState: const RecordingState(
            finalizationStage: FinalizationStage.compressingAudio,
          ),
          router: router,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('home page'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Record tab'));
      await tester.pump(); // start notice animation

      expect(find.text('Saving the recording. Wait a moment.'), findsOneWidget);
      expect(
        noticeFill(tester, 'Saving the recording. Wait a moment.'),
        AppColors.light.primary,
      );
      expect(
        find.byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.info),
        findsOneWidget,
      );
      // Did NOT navigate
      expect(find.text('record page'), findsNothing);
      expect(find.text('home page'), findsOneWidget);
    },
  );

  testWidgets('the Record tab drops the search focus, so the keyboard stays '
      'shut when the recording screen closes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = _buildRouter(
      screens: {
        '/home': (_) => Scaffold(
          body: Consumer(
            builder: (_, ref, _) =>
                TextField(focusNode: ref.watch(recordingsSearchFocusProvider)),
          ),
        ),
      },
    );
    await tester.pumpWidget(
      _harness(recordingState: const RecordingState(), router: router),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasPrimaryFocus, isTrue);

    await tester.tap(find.bySemanticsLabel('Record tab'));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    expect(field.focusNode.hasFocus, isFalse);
  });

  for (final (kind, says, action) in [
    (FinalizationErrorKind.finalizationFailed, "Couldn't save", 'See To save'),
    (FinalizationErrorKind.noSegments, 'No audio was kept.', 'Record again'),
  ]) {
    testWidgets('on the phone, a tap on a tab after a failed save '
        '(${kind.name}) opens the failure', (tester) async {
      await pumpApp(
        tester,
        at: '/recordings',
        overrides: [
          isWebPlatformProvider.overrideWithValue(false),
          recordingSessionNotifierProvider.overrideWith(
            () => _FakeRecordingSessionNotifier(
              RecordingState(finalizationErrorKind: kind),
            ),
          ),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
          inviteNotifierProvider.overrideWith(_FakeInviteNotifier.new),
        ],
      );

      await tester.tap(find.bySemanticsLabel('Home tab'));
      await tester.pumpAndSettle();

      expect(find.text('Saving the recording. Wait a moment.'), findsNothing);
      expect(find.byType(RecordingStep), findsOneWidget);
      expect(find.text(says), findsOneWidget);
      expect(find.text(action), findsOneWidget);
    });
  }

  for (final (from, tap, arrives, keeps) in [
    ('/record', 'Home tab', 'home page', false),
    ('/home', 'Record', 'record page', true),
  ]) {
    testWidgets('on the web, with nothing kept, the menu leaves $from', (
      tester,
    ) async {
      const failed = RecordingState(
        finalizationErrorKind: FinalizationErrorKind.captureInterrupted,
      );
      final rec = _FakeRecordingSessionNotifier(failed);
      final router = _buildRouter();
      await _pumpShell(
        tester,
        rec: rec,
        auth: _FakeAuthNotifier(const AuthState(currentUser: _testUser)),
        web: true,
        router: router,
      );
      router.go(from);
      await tester.pumpAndSettle();

      await tester.tap(
        keeps
            ? find.widgetWithText(AppButton, tap)
            : find.bySemanticsLabel(tap),
      );
      await tester.pumpAndSettle();

      expect(find.text(arrives), findsOneWidget);
      expect(find.text('Saving the recording. Wait a moment.'), findsNothing);
      expect(rec.state.hasFinalizationError, keeps);
    });
  }

  testWidgets(
    'on the web, tapping a tab while a recording decision is pending shows '
    'the discard dialog; Cancel keeps user on current page',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final router = _buildRouter();
      await tester.pumpWidget(
        _harness(
          recordingState: const RecordingState(),
          pendingDecision: const RecordingResult(
            filePath: '/tmp/recording_test.m4a',
            durationSeconds: 5.0,
          ),
          router: router,
          web: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Record tab'));
      await tester.pumpAndSettle();

      // Discard dialog appears
      expect(find.text('Discard Recording?'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Keep for later'), findsNothing);

      // Cancel keeps user on /home
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('record page'), findsNothing);
      expect(find.text('home page'), findsOneWidget);
    },
  );

  const sent = SaveRecordingState(sending: true);
  const discarded = SaveRecordingState(discarding: true);
  for (final (where, web, size, busy) in [
    ('in the browser', true, const Size(400, 800), null),
    ('on a wide phone', false, const Size(1200, 900), null),
    ('in the browser while it is sent', true, const Size(400, 800), sent),
    (
      'in the browser while it is discarded',
      true,
      const Size(400, 800),
      discarded,
    ),
  ]) {
    testWidgets('$where, a tap on Home while a recording with a session waits '
        'on its form asks nothing, and keeps it in «To save» unless busy', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final docs = Directory.systemTemp.createTempSync('eng3132_');
      addTearDown(() => docs.deleteSync(recursive: true));
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final waiting = await _seedFinishedRecording(db, docs.path);
      final router = _buildRouter();

      await tester.pumpWidget(
        _harness(
          recordingState: const RecordingState(),
          pendingDecision: waiting,
          router: router,
          web: web,
          alsoOverride: [
            appDatabaseProvider.overrideWithValue(db),
            authNotifierProvider.overrideWith(
              () => _FakeAuthNotifier(const AuthState(currentUser: _testUser)),
            ),
            recoveryCoordinatorProvider.overrideWith(
              (ref) => RecoveryCoordinator(
                ref,
                disk: RecoveryDisk(documentsPath: () async => docs.path),
              ),
            ),
            if (busy != null)
              saveRecordingProvider.overrideWith(() => _Busy(busy)),
          ],
        ),
      );
      router.go('/recordings');
      await tester.pumpAndSettle();
      final app = ProviderScope.containerOf(
        tester.element(find.byType(AppShell)),
      );
      if (busy != null) app.listen(saveRecordingProvider(waiting), (_, _) {});

      await tester.runAsync(() async {
        await tester.tap(find.bySemanticsLabel('Home tab'));
        if (busy != null) {
          return Future<void>.delayed(const Duration(milliseconds: 100));
        }
        // Keeping it goes through the disk and the database, for as long as
        // they take, and the list of what waits is read again once the claim
        // of unowned recordings answers.
        final slowest = DateTime.now().add(const Duration(seconds: 10));
        while (app.read(pendingRecordingDecisionProvider) != null &&
            DateTime.now().isBefore(slowest)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        await app.read(unownedPendingClaimProvider.future);
        await app.read(recoveryCoordinatorProvider).refresh();
      });
      await tester.pump();

      expect(
        find.text('Saving the recording. Wait a moment.'),
        busy == sent ? findsOneWidget : findsNothing,
      );
      await tester.pumpAndSettle();
      expect(
        find.text(busy != null ? 'recordings page' : 'home page'),
        findsOne,
      );
      expect(File(waiting.filePath).existsSync(), isTrue);
      expect(app.read(interruptedSessionsProvider).map((s) => s.sessionId), [
        if (busy == null) waiting.sessionId,
      ]);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (name, active, opens, label) in [
    (
      'with no active project leaves the person where they are',
      null,
      false,
      'Record, off: you are not in a project yet',
    ),
    (
      'with an active project opens the record page',
      _project,
      true,
      'Record tab',
    ),
  ]) {
    testWidgets('a tap on the record disc «$label» $name', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _harness(
          recordingState: const RecordingState(),
          router: _buildRouter(),
          activeProject: active,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(label), findsOneWidget);

      await tester.tap(find.byType(RoundButton));
      await tester.pumpAndSettle();

      expect(find.text(opens ? 'record page' : 'home page'), findsOneWidget);
    });
  }

  group('the web menu while a recording goes on (ENG-3108)', () {
    const going = RecordingState(
      isRecording: true,
      sessionId: 's1',
      elapsed: Duration(minutes: 3, seconds: 12),
    );
    const spoken = 'Recording, 3 minutes and 12 seconds. Back to the recording';

    Finder word(String text) => find.descendant(
      of: find.byType(WebSidebar),
      matching: find.widgetWithText(AppButton, text),
    );
    Future<void> pumpMenu(
      WidgetTester tester,
      _FakeRecordingSessionNotifier rec,
    ) => _pumpShell(
      tester,
      rec: rec,
      auth: _FakeAuthNotifier(const AuthState(currentUser: _testUser)),
      web: true,
    );

    for (final (name, state, byScreenReader) in [
      ('recording', going, false),
      ('paused', going.copyWith(isPaused: true), true),
    ]) {
      testWidgets('$name, «Recording · 3:12» is reached by focus and opens the '
          'recording screen', (tester) async {
        final rec = _FakeRecordingSessionNotifier(state);
        await pumpMenu(tester, rec);
        expect(word('Recording · 3:12'), findsOneWidget);
        expect(
          find.descendant(
            of: word('Recording · 3:12'),
            matching: find.byWidgetPredicate(
              (w) => w is BrushSign && w.sign == Sign.mic,
            ),
          ),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(spoken)),
          isSemantics(
            isButton: true,
            hasTapAction: true,
            isFocusable: true,
            hasFocusAction: true,
          ),
        );

        if (byScreenReader) {
          tester.semantics.tap(find.semantics.byLabel(spoken));
        } else {
          await tester.tap(word('Recording · 3:12'));
        }
        await tester.pumpAndSettle();

        expect(find.text('record page'), findsOneWidget);
      });
    }

    testWidgets('with the active project gone, the button still leads back to '
        'the recording screen', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final app = await pumpApp(
        tester,
        at: '/home',
        overrides: [
          isWebPlatformProvider.overrideWithValue(true),
          recordingSessionNotifierProvider.overrideWith(
            () => _FakeRecordingSessionNotifier(going),
          ),
          projectNotifierProvider.overrideWith(() => _Projects(null)),
          storageGuardProvider.overrideWithValue(_Storage()),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
          noiseSensitivityProvider.overrideWith(_Medium.new),
          homeNotifierProvider.overrideWith(_QuietHome.new),
          latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      tester.view.physicalSize = const Size(1280, 810) * 3.0;
      await settle(tester);

      await tester.tap(word('Recording · 3:12'));
      await settle(tester);

      expect(find.byType(RecordingStep), findsOneWidget);
      expect(app.read(recordingSessionNotifierProvider).sessionId, 's1');
    });

    testWidgets('the time follows the session, and «Record» comes back when it '
        'ends', (tester) async {
      final rec = _FakeRecordingSessionNotifier(going);
      await pumpMenu(tester, rec);

      rec.state = going.copyWith(
        elapsed: const Duration(minutes: 3, seconds: 13),
      );
      await tester.pump();
      expect(word('Recording · 3:13'), findsOneWidget);

      rec.state = _idle;
      await tester.pump();
      expect(word('Record'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Back to the recording')),
        findsNothing,
      );
    });
  });

  group('the spoken time of a recording going on (ENG-3108)', () {
    for (final (language, seconds, heard) in [
      ('pt', 20, 'Gravando, 0 minutos e 20 segundos. Voltar para a gravação'),
      ('pt', 180, 'Gravando, 3 minutos e 0 segundos. Voltar para a gravação'),
      (
        'fr',
        20,
        "Enregistrement, 0 minute et 20 secondes. Revenir à l'enregistrement",
      ),
      (
        'fr',
        180,
        "Enregistrement, 3 minutes et 0 seconde. Revenir à l'enregistrement",
      ),
    ]) {
      test('in $language at $seconds s it says the zero', () {
        final l10n = lookupAppLocalizations(Locale(language));
        expect(
          l10n.nav_recordingBandSpoken(0, seconds ~/ 60, seconds % 60),
          heard,
        );
      });
    }
  });

  group('a recording going on in the background (ENG-3097)', () {
    const going = RecordingState(
      isRecording: true,
      sessionId: 's1',
      elapsed: Duration(minutes: 3, seconds: 12),
    );
    const band = 'Recording, 3 minutes and 12 seconds. Back to the recording';
    const disc = 'Recording. Back to the recording';

    Future<ProviderContainer> pumpAt(
      WidgetTester tester,
      String path,
      RecordingState state,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final router = _buildRouter();
      await tester.pumpWidget(_harness(recordingState: state, router: router));
      router.go(path);
      await tester.pumpAndSettle();
      return ProviderScope.containerOf(tester.element(find.byType(AppShell)));
    }

    for (final (name, state) in [
      ('recording', going),
      ('paused', going.copyWith(isPaused: true)),
    ]) {
      for (final page in ['home', 'recordings']) {
        testWidgets('while $name, the band «Recording · 3:12» stands above '
            '«$page page»', (tester) async {
          await pumpAt(tester, '/$page', state);

          expect(find.text('Recording · 3:12'), findsOneWidget);
          expect(
            tester.getRect(find.bySemanticsLabel(band)).bottom,
            lessThanOrEqualTo(
              tester.getTopLeft(find.byKey(ValueKey('$page-screen'))).dy,
            ),
          );
        });
      }
    }

    for (final (name, state) in [
      ('no session', _idle),
      ('a recording', going),
    ]) {
      testWidgets('with $name, a screen keeps the bar clear at its foot and '
          'the keyboard is taken off once', (tester) async {
        late MediaQueryData seen;
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(bottom: 34);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _harness(
            recordingState: state,
            router: _buildRouter(
              screens: {
                '/home': (context) {
                  seen = MediaQuery.of(context);
                  return const Text('home page');
                },
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(seen.padding.bottom, 111);

        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await tester.pumpAndSettle();

        expect(seen.viewInsets.bottom, 0);
      });
    }

    testWidgets('past an hour the band says the hours', (tester) async {
      await pumpAt(
        tester,
        '/home',
        going.copyWith(elapsed: const Duration(hours: 1, minutes: 5)),
      );

      expect(find.text('Recording · 1:05:00'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Recording, 1 hour, 5 minutes and 0 seconds. Back to the recording',
        ),
        findsOneWidget,
      );
    });

    testWidgets('with no session there is no band', (tester) async {
      await pumpAt(tester, '/home', _idle);

      expect(find.bySemanticsLabel(band), findsNothing);
      expect(find.textContaining('Recording ·'), findsNothing);
    });

    for (final (name, label) in [('band', band), ('disc', disc)]) {
      testWidgets('a tap on the $name «$label» opens the recording screen '
          'with the same session', (tester) async {
        final app = await pumpAt(tester, '/recordings', going);

        await tester.tap(find.bySemanticsLabel(label));
        await tester.pumpAndSettle();

        expect(find.text('record page'), findsOneWidget);
        expect(app.read(recordingSessionNotifierProvider).sessionId, 's1');
        expect(app.read(recordingSessionNotifierProvider).isRecording, isTrue);
      });
    }
  });

  group('the record disc records at once (ENG-3121)', () {
    late AppDatabase db;
    late _Recorder recorder;

    setUpAll(() {
      registerFallbackValue(const RecordConfig());
      registerFallbackValue(Duration.zero);
    });

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      recorder = _Recorder();
      when(() => recorder.hasPermission()).thenAnswer((_) async => true);
      when(
        () => recorder.start(any(), path: any(named: 'path')),
      ).thenAnswer((_) async {});
      when(
        () => recorder.onAmplitudeChanged(any()),
      ).thenAnswer((_) => const Stream<Amplitude>.empty());
      when(
        () => recorder.onStateChanged(),
      ).thenAnswer((_) => const Stream<RecordState>.empty());
      when(() => recorder.dispose()).thenAnswer((_) async {});
      when(
        () => recorder.isEncoderSupported(AudioEncoder.opus),
      ).thenAnswer((_) async => true);
      when(
        () => recorder.isEncoderSupported(AudioEncoder.aacLc),
      ).thenAnswer((_) async => false);
    });

    Future<ProviderContainer> tapDisc(
      WidgetTester tester, {
      Project? activeProject = _project,
      _Storage? storage,
      bool afterKept = false,
      List<Override> alsoOverride = const [],
    }) async {
      final app = await pumpApp(
        tester,
        at: '/home',
        overrides: [
          projectNotifierProvider.overrideWith(() => _Projects(activeProject)),
          homeNotifierProvider.overrideWith(_QuietHome.new),
          latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
          appDatabaseProvider.overrideWithValue(db),
          isWebPlatformProvider.overrideWithValue(true),
          webAudioRecorderFactoryProvider.overrideWithValue(() => recorder),
          storageGuardProvider.overrideWithValue(storage ?? _Storage()),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
          noiseSensitivityProvider.overrideWith(_Medium.new),
          ...alsoOverride,
        ],
      );
      addTearDown(db.close);
      if (afterKept) await _openKeptThenGoHome(tester, app);
      await tester.tap(find.byType(RoundButton));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      return app;
    }

    Future<void> leave(WidgetTester tester, ProviderContainer app) async {
      await tester.pumpWidget(const SizedBox());
      app.dispose();
    }

    Future<List<RecordingSession>> sessions() =>
        db.select(db.recordingSessions).get();

    testWidgets('a tap opens the recording screen already recording, '
        'with no question first', (tester) async {
      final app = await tapDisc(tester);

      expect(find.byType(RecordingStep), findsOneWidget);
      expect(app.read(recordingSessionNotifierProvider).isRecording, isTrue);
      await leave(tester, app);
    });

    testWidgets('on a wide window the recording goes on while the person '
        'opens Home and then Recordings from the menu', (tester) async {
      final app = await tapDisc(tester);
      tester.view.physicalSize = const Size(1280, 800) * 3.0;
      await tester.pump();
      final recording = app.read(recordingSessionNotifierProvider);
      expect(find.text('Minimize'), findsNothing);
      expect(
        find.text(
          'You can use the menu while you record. The recording goes on.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Home tab'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.bySemanticsLabel('Recordings tab'));
      await tester.pump(const Duration(seconds: 2));

      final later = app.read(recordingSessionNotifierProvider);
      expect(find.byType(RecordingsListScreen), findsOneWidget);
      expect(find.text('Leave without saving?'), findsNothing);
      expect(later.isRecording, isTrue);
      expect(later.sessionId, recording.sessionId);
      expect(later.elapsed, greaterThan(recording.elapsed));

      await tester.tap(
        find.descendant(
          of: find.byType(WebSidebar),
          matching: find.textContaining('Recording · '),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(RecordingStep), findsOneWidget);
      expect(
        app.read(recordingSessionNotifierProvider).sessionId,
        recording.sessionId,
      );
      expect(await sessions(), hasLength(1));
      await leave(tester, app);
    });

    testWidgets('the browser back button leaves the recording screen, and the '
        'take goes on with the page still asking', (tester) async {
      var leaveAsks = false;
      final app = await tapDisc(
        tester,
        alsoOverride: [
          leaveWarningProvider.overrideWithValue((on) => leaveAsks = on),
        ],
      );
      tester.view.physicalSize = const Size(1280, 800) * 3.0;
      await tester.pump();
      final recording = app.read(recordingSessionNotifierProvider);

      await simulateBrowserBack('/home');
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      final later = app.read(recordingSessionNotifierProvider);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(RecordingStep), findsNothing);
      expect(later.isRecording, isTrue);
      expect(later.sessionId, recording.sessionId);
      expect(later.elapsed, greaterThan(recording.elapsed));
      expect(
        find.descendant(
          of: find.byType(WebSidebar),
          matching: find.textContaining('Recording · '),
        ),
        findsOneWidget,
      );
      expect(leaveAsks, isTrue);

      await simulateBrowserBack('/record');
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(RecordingStep), findsOneWidget);
      expect(find.text('Tap to Record'), findsNothing);
      expect(
        app.read(recordingSessionNotifierProvider).sessionId,
        recording.sessionId,
      );
      expect(await sessions(), hasLength(1));
      await leave(tester, app);
    });

    Future<void> withBlob(Future<void> Function() body) {
      SharedPreferences.setMockInitialValues({});
      when(
        () => recorder.stop(),
      ).thenAnswer((_) async => 'https://b.invalid/a');
      return http.runWithClient(
        body,
        () => MockClient((_) async => http.Response.bytes(const [], 200)),
      );
    }

    bool shows(Finder finder) => finder.evaluate().isNotEmpty;

    Future<String> discardOnTheScreen(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Discard'));
      await pumpUntil(tester, () => shows(find.text('Undo')));
      await tester.pump(const Duration(seconds: 1));
      final key = (await sessions()).first.finalizedAudioPath!;
      addTearDown(() {
        if (File(key).existsSync()) File(key).deleteSync();
      });
      return key;
    }

    testWidgets('on the web the discarded audio leaves the browser when the '
        '«Undo» notice closes', (tester) async {
      await withBlob(() async {
        final app = await tapDisc(tester);
        final key = await discardOnTheScreen(tester);
        expect(File(key).existsSync(), isTrue);

        await pumpUntil(tester, () => !File(key).existsSync());

        expect(find.text('Undo'), findsNothing);
        await leave(tester, app);
      });
    });

    testWidgets('on the web «Undo» opens the form and keeps the audio', (
      tester,
    ) async {
      await withBlob(() async {
        final app = await tapDisc(tester);
        final key = await discardOnTheScreen(tester);

        await tester.tap(find.text('Undo'));
        await pumpUntil(tester, () => shows(find.byType(SaveRecordingForm)));
        await pumpUntil(tester, () => !shows(find.text('Undo')));
        await tester.pump(const Duration(seconds: 1));

        expect(File(key).existsSync(), isTrue);
        await leave(tester, app);
      });
    });

    testWidgets('«Undo» while a second recording goes opens no form and says '
        'the first is kept', (tester) async {
      const kept =
          'The audio was kept in «To save». You can save it from there.';
      await withBlob(() async {
        final app = await tapDisc(tester);
        await discardOnTheScreen(tester);
        await tester.tap(find.byType(RoundButton));
        await pumpUntil(
          tester,
          () => app.read(recordingSessionNotifierProvider).isRecording,
        );
        final second = app.read(recordingSessionNotifierProvider).sessionId;

        await tester.tap(find.text('Undo'));
        await pumpUntil(tester, () => shows(find.text(kept)));

        expect(find.byType(SaveRecordingForm), findsNothing);
        expect(app.read(recordingSessionNotifierProvider).sessionId, second);
        await leave(tester, app);
      });
    });

    testWidgets('the recording is classified with the unclassified sentinels '
        'and no register', (tester) async {
      final app = await tapDisc(tester);

      final rows = await sessions();
      expect(rows, hasLength(1));
      expect(rows.single.projectId, _project.id);
      expect(rows.single.genreId, kUnclassifiedGenreId);
      expect(rows.single.subcategoryId, kUnclassifiedSubcategoryId);
      expect(rows.single.registerId, isNull);
      await leave(tester, app);
    });

    Future<void> expectReady(WidgetTester tester, ProviderContainer app) async {
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Tap to Record'), findsOneWidget);
      expect(app.read(recordingSessionNotifierProvider).isInProgress, isFalse);
      expect(await sessions(), isEmpty);
      verifyNever(() => recorder.start(any(), path: any(named: 'path')));
    }

    Future<ProviderContainer> loadedAtRecord(
      WidgetTester tester, {
      Size size = const Size(390, 844),
      String at = '/record',
    }) async {
      final app = await pumpApp(
        tester,
        at: at,
        size: size,
        overrides: [
          projectNotifierProvider.overrideWith(() => _Projects(_project)),
          homeNotifierProvider.overrideWith(_QuietHome.new),
          latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
          appDatabaseProvider.overrideWithValue(db),
          isWebPlatformProvider.overrideWithValue(true),
          webAudioRecorderFactoryProvider.overrideWithValue(() => recorder),
          storageGuardProvider.overrideWithValue(_Storage()),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
          noiseSensitivityProvider.overrideWith(_Medium.new),
        ],
      );
      addTearDown(db.close);
      return app;
    }

    testWidgets('on the web a reload or a link on /record starts nothing', (
      tester,
    ) async {
      final app = await loadedAtRecord(tester);

      await expectReady(tester, app);
      await leave(tester, app);
    });

    testWidgets('on the web the browser back and forward start nothing', (
      tester,
    ) async {
      final app = await loadedAtRecord(tester);

      await simulateBrowserBack('/home');
      await tester.pump(const Duration(seconds: 1));
      await simulateBrowserBack('/record');
      await tester.pump();

      await expectReady(tester, app);
      await leave(tester, app);
    });

    testWidgets('on the web «Gravar» on the ready screen starts at once', (
      tester,
    ) async {
      final app = await loadedAtRecord(tester, size: const Size(1280, 800));
      await expectReady(tester, app);

      await tester.tap(
        find.descendant(
          of: find.byType(WebSidebar),
          matching: find.byType(AppButton),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));

      expect(app.read(recordingSessionNotifierProvider).isRecording, isTrue);
      expect(await sessions(), hasLength(1));
      await leave(tester, app);
    });

    Future<void> tapGravar(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(WebSidebar),
          matching: find.byType(AppButton),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('on the web a cancelled count returns to the page it came '
        'from, with its filter', (tester) async {
      final app = await loadedAtRecord(
        tester,
        size: const Size(1280, 800),
        at: '/recordings',
      );
      await tester.pump(const Duration(seconds: 1));
      await app
          .read(recordingsListNotifierProvider.notifier)
          .setGenreFilter('g1', refresh: false);

      await tapGravar(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byType(RecordingCountdown));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(RecordingsListScreen), findsOneWidget);
      expect(app.read(recordingsListNotifierProvider).activeFilterCount, 1);
      expect(await sessions(), isEmpty);
      await leave(tester, app);
    });

    for (final cancel in [false, true]) {
      testWidgets('on a wide window the side bar is out of reach from the '
          'tap until the recording ${cancel ? 'is cancelled' : 'starts'}', (
        tester,
      ) async {
        final app = await loadedAtRecord(tester, size: const Size(1280, 800));
        expect(find.byType(WebSidebar).hitTestable(), findsOneWidget);

        final semantics = tester.ensureSemantics();
        expect(find.semantics.byLabel('Recordings tab'), findsOneWidget);

        await tapGravar(tester);
        expect(find.byType(WebSidebar).hitTestable(), findsNothing);
        await tester.pump(const Duration(seconds: 2));
        expect(find.byType(WebSidebar).hitTestable(), findsNothing);
        expect(find.semantics.byLabel('Recordings tab'), findsNothing);
        for (var i = 0; i < 8; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          final focus = FocusManager.instance.primaryFocus?.context;
          expect(focus?.findAncestorWidgetOfExactType<WebSidebar>(), isNull);
        }

        if (cancel) await tester.tap(find.byType(RecordingCountdown));
        await tester.pump(const Duration(seconds: 5));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(WebSidebar).hitTestable(), findsOneWidget);
        expect(find.semantics.byLabel('Recordings tab'), findsOneWidget);
        semantics.dispose();
        await leave(tester, app);
      });
    }

    testWidgets('on the web a tap does not carry over to a later address', (
      tester,
    ) async {
      await withBlob(() async {
        final app = await tapDisc(tester);
        await discardOnTheScreen(tester);

        app.read(routerProvider).go('/record');
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Tap to Record'), findsOneWidget);
        expect(
          app.read(recordingSessionNotifierProvider).isInProgress,
          isFalse,
        );
        await leave(tester, app);
      });
    });

    testWidgets('on a phone /record still starts at once', (tester) async {
      final microphone = refuseMicrophone(addTearDown);
      final app = await pumpApp(
        tester,
        at: '/record',
        settled: false,
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          storageGuardProvider.overrideWithValue(_Storage()),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
          noiseSensitivityProvider.overrideWith(_Medium.new),
        ],
      );
      addTearDown(db.close);
      await tester.pump(const Duration(seconds: 1));

      expect(microphone.asked, isNotEmpty);
      await leave(tester, app);
    });

    testWidgets('after a kept recording sent the person Home, a tap opens '
        'the recording screen, recording', (tester) async {
      final app = await tapDisc(tester, afterKept: true);

      expect(find.byType(RecordingStep), findsOneWidget);
      expect(app.read(recordingSessionNotifierProvider).isRecording, isTrue);
      await leave(tester, app);
    });

    testWidgets('with the microphone refused a tap opens the blocked screen '
        'and starts no session', (tester) async {
      refuseMicrophone(addTearDown);
      final app = await tapDisc(
        tester,
        alsoOverride: [isWebPlatformProvider.overrideWithValue(false)],
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(MicrophoneBlockedScreen), findsOneWidget);
      expect(app.read(recordingSessionNotifierProvider).sessionId, isNull);
      expect(
        (await sessions()).map((s) => s.status),
        everyElement('discarded'),
      );
      await leave(tester, app);
    });

    testWidgets('on the web a refused microphone opens no blocked screen', (
      tester,
    ) async {
      when(() => recorder.hasPermission()).thenAnswer((_) async => false);
      final app = await tapDisc(tester);
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(MicrophoneBlockedScreen), findsNothing);
      expect(find.byType(RecordingStep), findsOneWidget);
      expect(app.read(recordingSessionNotifierProvider).sessionId, isNull);
      await leave(tester, app);
    });

    testWidgets('on the blocked screen, Abrir ajustes opens the phone '
        'settings and close goes Home', (tester) async {
      refuseMicrophone(addTearDown);
      var opened = 0;
      final app = await tapDisc(
        tester,
        alsoOverride: [
          isWebPlatformProvider.overrideWithValue(false),
          openAppSettingsProvider.overrideWithValue(() async => opened++),
        ],
      );
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(opened, 1);

      await tester.tap(find.byType(RoundButton));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(HomeScreen), findsOneWidget);
      await leave(tester, app);
    });

    testWidgets('with no active project a tap records nothing and stays on '
        'Home', (tester) async {
      final app = await tapDisc(tester, activeProject: null);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(app.read(recordingSessionNotifierProvider).isRecording, isFalse);
      expect(await sessions(), isEmpty);
    });

    group('the storage guard answers the disc', () {
      testWidgets('with no space a tap starts no session and says so', (
        tester,
      ) async {
        final app = await tapDisc(tester, storage: _answering(_full));
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('No room to record'), findsOneWidget);
        expect(
          find.text('Delete from the device what was already sent.'),
          findsOneWidget,
        );
        expect(await sessions(), isEmpty);
        expect(app.read(recordingSessionNotifierProvider).isRecording, isFalse);
        await leave(tester, app);
      });

      testWidgets('with no space «Free up space» opens Profile', (
        tester,
      ) async {
        final app = await tapDisc(
          tester,
          storage: _answering(_full),
          alsoOverride: [
            syncNotifierProvider.overrideWith(_CountingSync.new),
            localRecordingRepositoryProvider.overrideWithValue(_NothingKept()),
          ],
        );
        await tester.pump(const Duration(seconds: 1));

        await tester.tap(find.text('Free up space'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final router = app.read(routerProvider);
        expect(router.routerDelegate.currentConfiguration.uri.path, '/profile');
        expect(await sessions(), isEmpty);
        await leave(tester, app);
      });

      testWidgets('with no space «Not now» stays and starts nothing', (
        tester,
      ) async {
        final app = await tapDisc(tester, storage: _answering(_full));
        await tester.pump(const Duration(seconds: 1));

        await tester.tap(find.text('Not now'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('No room to record'), findsNothing);
        expect(find.byType(RecordingStep), findsOneWidget);
        expect(await sessions(), isEmpty);
        await leave(tester, app);
      });

      testWidgets('with little space nothing records until «Record»', (
        tester,
      ) async {
        final app = await tapDisc(tester, storage: _answering(_tight));
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Low space'), findsOneWidget);
        expect(find.text('About 4 minutes of recording fit.'), findsOneWidget);
        expect(await sessions(), isEmpty);

        await tester.tap(find.text('Record'));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(seconds: 5));

        expect(app.read(recordingSessionNotifierProvider).isRecording, isTrue);
        expect(await sessions(), hasLength(1));
        await leave(tester, app);
      });

      testWidgets('with little space «Not now» starts nothing', (tester) async {
        final app = await tapDisc(tester, storage: _answering(_tight));
        await tester.pump(const Duration(seconds: 1));

        await tester.tap(find.text('Not now'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Low space'), findsNothing);
        expect(app.read(recordingSessionNotifierProvider).isRecording, isFalse);
        expect(await sessions(), isEmpty);
        await leave(tester, app);
      });
    });

    testWidgets('a tap on the screen while the disc is still starting '
        'starts one recording, not two', (tester) async {
      final storage = _Storage(Completer());
      final app = await tapDisc(tester, storage: storage);

      await tester.pump(const Duration(seconds: 1));
      expect(app.read(recordingSessionNotifierProvider).isRecording, isFalse);
      await tester.tap(find.byType(RecordingStep));
      await tester.pump();
      storage.answer.complete(_roomy);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));

      expect(await sessions(), hasLength(1));
      await leave(tester, app);
    });

    testWidgets('disc, Home, disc while the microphone permission is still '
        'asked starts one recording, not two', (tester) async {
      final permission = Completer<bool>();
      when(() => recorder.hasPermission()).thenAnswer((_) => permission.future);
      final app = await tapDisc(tester);

      app.read(routerProvider).go('/home');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.byType(RoundButton));
      await tester.pump(const Duration(seconds: 1));
      permission.complete(true);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 5));

      expect(await sessions(), hasLength(1));
      expect(app.read(recordingSessionNotifierProvider).isRecording, isTrue);
      await leave(tester, app);
    });

    testWidgets('disc, then Home before the microphone permission is '
        'granted, leaves no recording running', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final permission = Completer<bool>();
      when(() => recorder.hasPermission()).thenAnswer((_) => permission.future);
      final app = await tapDisc(tester);

      app.read(routerProvider).go('/home');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(HomeScreen), findsOneWidget);
      permission.complete(true);
      await tester.pump(const Duration(seconds: 1));

      await tester.pump(const Duration(seconds: 5));

      expect(app.read(recordingSessionNotifierProvider).isInProgress, isFalse);
      expect(await sessions(), isEmpty);
      await leave(tester, app);
    });

    testWidgets('a kept recording opened while Record still holds its '
        'screen starts no recording and never opens the microphone', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final permission = Completer<bool>();
      when(() => recorder.hasPermission()).thenAnswer((_) => permission.future);
      final app = await tapDisc(
        tester,
        alsoOverride: [
          readFileBytesProvider.overrideWithValue((_) async => Uint8List(0)),
        ],
      );
      app.read(routerProvider).go('/home');
      await tester.pump(const Duration(seconds: 1));
      permission.complete(true);
      for (var hop = 0; hop < 10; hop++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
      }
      final before = (await sessions()).length;
      clearInteractions(recorder);

      await _openKept(tester, app);
      for (var hop = 0; hop < 10; hop++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(app.read(recordingSessionNotifierProvider).isInProgress, isFalse);
      expect((await sessions()).length, before);
      verifyNever(() => recorder.start(any(), path: any(named: 'path')));
      await leave(tester, app);
    });

    testWidgets('a link to /recovery-confirm with nothing pending lands on '
        'Home', (tester) async {
      final app = await pumpApp(
        tester,
        at: '/recovery-confirm',
        overrides: [
          homeNotifierProvider.overrideWith(_QuietHome.new),
          latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(db.close);

      expect(find.byType(HomeScreen), findsOneWidget);
      await leave(tester, app);
    });

    testWidgets('a link to /record with no active project lands on Home and '
        'records nothing', (tester) async {
      final app = await pumpApp(
        tester,
        at: '/record',
        settled: false,
        overrides: [
          projectNotifierProvider.overrideWith(() => _Projects(null)),
          homeNotifierProvider.overrideWith(_QuietHome.new),
          latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
          appDatabaseProvider.overrideWithValue(db),
          isWebPlatformProvider.overrideWithValue(true),
          webAudioRecorderFactoryProvider.overrideWithValue(() => recorder),
          storageGuardProvider.overrideWithValue(_Storage()),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
        ],
      );
      addTearDown(db.close);
      await tester.pump();
      await tester.pump();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await sessions(), isEmpty);
      await leave(tester, app);
    });

    Future<ProviderContainer> idleAt(
      WidgetTester tester,
      String path, {
      required bool web,
    }) async {
      final app = await pumpApp(
        tester,
        at: path,
        overrides: [
          homeNotifierProvider.overrideWith(_QuietHome.new),
          latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
          appDatabaseProvider.overrideWithValue(db),
          isWebPlatformProvider.overrideWithValue(web),
          storageGuardProvider.overrideWithValue(_Storage()),
          inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
        ],
      );
      addTearDown(db.close);
      return app;
    }

    for (final (web, path) in [(true, '/record'), (false, '/record')]) {
      testWidgets('the recording screen at $path (web: $web) has no bar', (
        tester,
      ) async {
        final app = await idleAt(tester, path, web: web);

        expect(find.byType(RecordingStep), findsOneWidget);
        expect(find.byType(FloatingNavBar), findsNothing);
        await leave(tester, app);
      });
    }

    testWidgets('Minimize before the start goes Home from /record on the web', (
      tester,
    ) async {
      final app = await idleAt(tester, '/record', web: true);

      await tester.tap(find.text('Minimize'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(HomeScreen), findsOneWidget);
      await leave(tester, app);
    });
  });

  testWidgets('idle state allows tab navigation without snackbar or dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = _buildRouter();
    await tester.pumpWidget(
      _harness(recordingState: const RecordingState(), router: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Record tab'));
    await tester.pumpAndSettle();

    expect(find.text('record page'), findsOneWidget);
    expect(find.text('Saving the recording. Wait a moment.'), findsNothing);
  });

  group('a minimised recording goes on (ENG-3123)', () {
    late AppDatabase db;
    late _FakeRecordingSessionNotifier rec;

    const inCourse = RecordingState(
      isRecording: true,
      sessionId: 's1',
      elapsed: Duration(minutes: 3, seconds: 12),
    );

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      rec = _FakeRecordingSessionNotifier(inCourse);
    });

    Future<ProviderContainer> minimisedAt(
      WidgetTester tester,
      String path, {
      List<Override> overrides = const [],
      bool settled = true,
    }) async {
      final app = await pumpApp(
        tester,
        at: path,
        settled: settled,
        overrides: [
          ...overrides,
          recordingSessionNotifierProvider.overrideWith(() => rec),
          storageGuardProvider.overrideWithValue(_Storage()),
          homeNotifierProvider.overrideWith(_QuietHome.new),
          latestRecordingsProvider.overrideWith((_) => const AsyncData([])),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(db.close);
      return app;
    }

    Future<void> openRecordingScreen(WidgetTester tester) async {
      await tester.tap(
        find.bySemanticsLabel('Recording. Back to the recording'),
      );
      await settle(tester);
      expect(find.byType(RecordingStep), findsOneWidget);
    }

    void expectStillRecording(ProviderContainer app) {
      final session = app.read(recordingSessionNotifierProvider);
      expect(session.isRecording, isTrue);
      expect(session.sessionId, 's1');
    }

    final leaves = [
      ('«Minimize»', (WidgetTester t) => t.tap(find.text('Minimize'))),
      ('the back gesture', (WidgetTester t) => t.binding.handlePopRoute()),
    ];

    for (final (origin, screen) in [
      ('/home', HomeScreen),
      ('/recordings', RecordingsListScreen),
    ]) {
      for (final (name, leave) in leaves) {
        testWidgets('$name from a recording opened on $origin lands back '
            'there, asking nothing', (tester) async {
          final app = await minimisedAt(tester, origin);
          await openRecordingScreen(tester);

          await leave(tester);
          await settle(tester);

          expect(find.byType(screen), findsOneWidget);
          expect(find.byType(RecordingStep), findsNothing);
          expect(find.text('Recording in progress'), findsNothing);
          expectStillRecording(app);
        });
      }
    }

    for (final (name, leave) in leaves) {
      testWidgets('$name with nothing beneath lands on Home', (tester) async {
        final app = await minimisedAt(tester, '/record');
        expect(find.byType(RecordingStep), findsOneWidget);

        await leave(tester);
        await settle(tester);

        expect(find.byType(HomeScreen), findsOneWidget);
        expectStillRecording(app);
      });
    }

    testWidgets('paused, «Minimize» and the disc bring back the same session '
        'still paused at 3:12', (tester) async {
      rec = _FakeRecordingSessionNotifier(inCourse.copyWith(isPaused: true));
      final app = await minimisedAt(tester, '/home');
      await openRecordingScreen(tester);
      await tester.tap(find.text('Minimize'));
      await settle(tester);

      await openRecordingScreen(tester);

      expectStillRecording(app);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('3:12')), findsOneWidget);
    });

    testWidgets('a tap on the band brings back the same session', (
      tester,
    ) async {
      final app = await minimisedAt(tester, '/recordings');

      await tester.tap(find.bySemanticsLabel(RegExp('^Recording, 3 minutes')));
      await settle(tester);

      expect(find.byType(RecordingStep), findsOneWidget);
      expectStillRecording(app);
    });

    testWidgets('«Discard» asks nothing, lands on Home and «Undo» opens the '
        'recording\'s form (ENG-3125)', (tester) async {
      final app = await minimisedAt(tester, '/home');
      await openRecordingScreen(tester);

      await tester.tap(find.text('Discard'));
      await settle(tester);

      expect(app.read(recordingSessionNotifierProvider).isInProgress, isFalse);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Recording discarded'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await settle(tester);

      expect(find.text('Who told it?'), findsOneWidget);
      expect(find.text('Could not undo.'), findsNothing);
    });

    for (final newPart in [false, true]) {
      testWidgets('an «Undo» that gives nothing back says so, reports the '
          'session and «Retry» asks again (new part: $newPart)', (
        tester,
      ) async {
        final reported = ReportedSessions();
        rec
          .._newPart = newPart
          .._refusals = 1;
        await minimisedAt(
          tester,
          '/home',
          overrides: [errorReporterProvider.overrideWithValue(reported)],
        );
        await openRecordingScreen(tester);
        await tester.tap(find.text('Discard'));
        await settle(tester);

        await tester.tap(find.text('Undo'));
        await settle(tester);

        expect(
          noticeFill(tester, 'Could not undo.'),
          AppColors.of(tester.element(find.byType(HomeScreen))).error,
        );
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(reported.ids, ['sess-1']);

        await tester.tap(find.text('Retry'));
        await settle(tester);

        expect(
          find.text('Who told it?'),
          newPart ? findsNothing : findsOneWidget,
        );
        expect(rec._newPartGivenBack, newPart ? ['sess-1', 'sess-1'] : isEmpty);
        expect(find.text('Could not undo.'), findsNothing);
      });
    }

    testWidgets('an «Undo» whose join fails says the recording is in «To '
        'save», with no «Retry»', (tester) async {
      rec._refusals = 1;
      final app = await minimisedAt(
        tester,
        '/home',
        overrides: [
          recoveryCoordinatorProvider.overrideWith((_) => _Listing()),
        ],
      );
      await openRecordingScreen(tester);
      await tester.tap(find.text('Discard'));
      await settle(tester);
      app.read(interruptedSessionsProvider.notifier).state = [
        InterruptedSession(
          sessionId: 'sess-1',
          genreId: 'g',
          subcategoryId: null,
          totalDuration: const Duration(seconds: 192),
          startedAt: DateTime(2026),
          segmentCount: 1,
          finished: false,
        ),
      ];

      await tester.tap(find.text('Undo'));
      await settle(tester);

      const back = 'The recording is back. It is in “To save”.';
      expect(
        noticeFill(tester, back),
        AppColors.of(tester.element(find.byType(HomeScreen))).primary,
      );
      expect(find.text('Retry'), findsNothing);

      await tester.tap(find.text('See To save'));
      await settle(tester);

      expect(find.byType(ParaSalvarSheet), findsOneWidget);
    });

    testWidgets('an «Undo» of a new part that cannot read its note says so '
        'and reports it', (tester) async {
      final reported = ReportedSessions();
      rec
        .._newPart = true
        .._throws = const FormatException('corrupt trash note');
      await minimisedAt(
        tester,
        '/home',
        overrides: [errorReporterProvider.overrideWithValue(reported)],
      );
      await openRecordingScreen(tester);
      await tester.tap(find.text('Discard'));
      await settle(tester);

      await tester.tap(find.text('Undo'));
      await settle(tester);

      expect(find.text('Could not undo.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(reported.ids, ['sess-1']);
    });

    testWidgets('an «Undo» of a new part that fails while its recording is '
        'listed in «To save» still offers «Retry»', (tester) async {
      rec
        .._newPart = true
        .._refusals = 1;
      final app = await minimisedAt(
        tester,
        '/home',
        overrides: [
          recoveryCoordinatorProvider.overrideWith((_) => _Listing()),
        ],
      );
      await openRecordingScreen(tester);
      await tester.tap(find.text('Discard'));
      await settle(tester);
      app.read(interruptedSessionsProvider.notifier).state = [
        InterruptedSession(
          sessionId: 'sess-1',
          genreId: 'g',
          subcategoryId: null,
          totalDuration: const Duration(seconds: 192),
          startedAt: DateTime(2026),
          segmentCount: 1,
          finished: false,
        ),
      ];

      await tester.tap(find.text('Undo'));
      await settle(tester);

      expect(find.text('Could not undo.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.textContaining('The recording is back'), findsNothing);
    });

    testWidgets('«Discard» while going on from a finished recording says «New '
        'part discarded», and «Undo» gives that part back', (tester) async {
      rec._newPart = true;
      await minimisedAt(tester, '/home');
      await openRecordingScreen(tester);

      await tester.tap(find.text('Discard'));
      await settle(tester);
      expect(find.text('New part discarded'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);

      expect(rec._newPartGivenBack, ['sess-1']);
      expect(find.text('Who told it?'), findsNothing);
    });

    testWidgets('on the web «Discard» asks nothing and lands on Home', (
      tester,
    ) async {
      final app = await minimisedAt(
        tester,
        '/home',
        overrides: [isWebPlatformProvider.overrideWithValue(true)],
      );
      await openRecordingScreen(tester);

      await tester.tap(find.text('Discard'));
      await settle(tester);

      expect(app.read(recordingSessionNotifierProvider).isInProgress, isFalse);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('a tap on «Recordings» opens the list and the session still '
        'records', (tester) async {
      final app = await minimisedAt(tester, '/home');

      await tester.tap(find.bySemanticsLabel('Recordings tab'));
      await settle(tester);

      expect(find.byType(RecordingsListScreen), findsOneWidget);
      expectStillRecording(app);

      await openRecordingScreen(tester);
      expectStillRecording(app);
    });

    testWidgets(
      'import from Recordings says to finish first and opens nothing',
      (tester) async {
        final app = await minimisedAt(tester, '/recordings');

        await tester.tap(find.bySemanticsLabel('Import audio'));
        await settle(tester);

        expect(find.byType(FileImportScreen), findsNothing);
        expect(
          find.byType(RecordingsListScreen, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.text(_finishFirst), findsOneWidget);
        expectStillRecording(app);
      },
    );

    testWidgets(
      '«Edit audio» on a recording says to finish first and cuts nothing',
      (tester) async {
        final app = await minimisedAt(
          tester,
          '/recording/r1',
          overrides: [
            recordingApiRepositoryProvider.overrideWithValue(_Loaded()),
          ],
          settled: false,
        );
        await tester.pump(const Duration(seconds: 1));

        tester.view.physicalSize = const Size(390, 1400) * 3;
        await tester.pump(const Duration(seconds: 1));

        await tester.tap(find.text('Edit audio'));
        await tester.pump(const Duration(seconds: 1));

        expect(find.text(_finishFirst), findsOneWidget);
        expectStillRecording(app);
      },
    );

    testWidgets('with no session, import from Recordings opens it', (
      tester,
    ) async {
      rec = _FakeRecordingSessionNotifier(const RecordingState());
      await minimisedAt(tester, '/recordings');

      await tester.tap(find.bySemanticsLabel('Import audio'));
      await tester.pump();

      expect(
        find.byType(FileImportScreen, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('with no session, «Edit audio» goes on to fetch the audio', (
      tester,
    ) async {
      rec = _FakeRecordingSessionNotifier(const RecordingState());
      await minimisedAt(
        tester,
        '/recording/r1',
        overrides: [
          recordingApiRepositoryProvider.overrideWithValue(_Loaded()),
        ],
        settled: false,
      );
      tester.view.physicalSize = const Size(390, 1400) * 3;
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text('Edit audio'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(_finishFirst), findsNothing);
      expect(find.text('Audio file not available'), findsOneWidget);
    });

    late _CountingSync sync;

    Future<ProviderContainer> tapInProfile(
      WidgetTester tester,
      String door,
    ) async {
      sync = _CountingSync();
      final app = await minimisedAt(
        tester,
        '/home',
        overrides: [
          syncNotifierProvider.overrideWith(() => sync),
          localRecordingRepositoryProvider.overrideWithValue(_NothingKept()),
          authNotifierProvider.overrideWith(
            () => _FakeAuthNotifier(const AuthState(currentUser: _testUser)),
          ),
        ],
        settled: false,
      );
      await tester.pump(const Duration(seconds: 1));
      unawaited(app.read(routerProvider).push('/profile'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.ensureVisible(find.text(door));
      await tester.tap(find.text(door));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return app;
    }

    for (final door in ['Log Out', 'Delete account', 'Sync Now']) {
      testWidgets('«$door» in Profile says to finish first, asks nothing, and '
          'the person stays signed in', (tester) async {
        final app = await tapInProfile(tester, door);

        expect(find.text(_finishFirst), findsOneWidget);
        expect(find.text('Delete your account?'), findsNothing);
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(app.read(authNotifierProvider).isAuthenticated, isTrue);
        expect(sync._sent, 0);
        expectStillRecording(app);
      });
    }

    for (final (door, today) in [
      ('Log Out', 'signs out'),
      ('Delete account', 'asks first'),
      ('Sync Now', 'sends the uploads'),
    ]) {
      testWidgets('with no session «$door» in Profile $today', (tester) async {
        rec = _FakeRecordingSessionNotifier(_idle);
        final app = await tapInProfile(tester, door);

        expect(find.text(_finishFirst), findsNothing);
        expect(switch (door) {
          'Log Out' => !app.read(authNotifierProvider).isAuthenticated,
          'Delete account' =>
            find.text('Delete your account?').evaluate().length == 1,
          _ => sync._sent == 1,
        }, isTrue);
      });
    }

    testWidgets('«Back» on the notice opens the same recording', (
      tester,
    ) async {
      final app = await tapInProfile(tester, 'Log Out');

      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text(_finishFirst),
            matching: find.byType(Row),
          ),
          matching: find.text('Back'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(RecordingStep), findsOneWidget);
      expectStillRecording(app);
    });

    testWidgets('«Back» after the recording stopped from outside opens no new '
        'recording', (tester) async {
      await tapInProfile(tester, 'Log Out');
      rec.stopFromOutside(
        const RecordingResult(filePath: '/s.m4a', durationSeconds: 192),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text('Back'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(RecordingStep, skipOffstage: false), findsNothing);
      expect(
        find.byType(SaveRecordingForm, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('a stop from outside that lost quality says so over the form', (
      tester,
    ) async {
      await minimisedAt(tester, '/recordings');

      rec.stopFromOutside(
        const RecordingResult(
          filePath: '/s.m4a',
          durationSeconds: 192,
          degraded: true,
        ),
      );
      await settle(tester);

      expect(
        find.text('Saved. The sound may have lost quality.'),
        findsOneWidget,
      );
    });

    for (final inView in [false, true]) {
      testWidgets('a stop from the notification on «Recordings» (recording '
          'screen in view: $inView) opens one form with that recording, over '
          'the list', (tester) async {
        await minimisedAt(tester, '/recordings');
        if (inView) await openRecordingScreen(tester);

        rec.stopFromOutside(
          const RecordingResult(filePath: '/s.m4a', durationSeconds: 192),
        );
        await settle(tester);

        expect(
          find.byType(SaveRecordingForm, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.textContaining(RegExp('^3:12 · ')), findsOneWidget);
        expect(
          find.byType(RecordingsListScreen, skipOffstage: false),
          findsOneWidget,
        );
      });
    }
  });

  group('the person at the foot of the web menu (ENG-3039)', () {
    Finder profileTap() => find.bySemanticsLabel('Profile of Test User');

    testWidgets('a screen reader hears the person and the exit by name', (
      tester,
    ) async {
      final rec = _FakeRecordingSessionNotifier(const RecordingState());
      final auth = _FakeAuthNotifier(const AuthState(currentUser: _testUser));

      await _pumpShell(tester, rec: rec, auth: auth);

      for (final name in ['Profile of Test User', 'Log Out']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(label: name, isButton: true, hasTapAction: true),
          reason: name,
        );
      }
    });

    testWidgets(
      'while a recording is being saved it shows the notice and stays',
      (tester) async {
        final rec = _FakeRecordingSessionNotifier(
          const RecordingState(
            finalizationStage: FinalizationStage.compressingAudio,
          ),
        );
        final auth = _FakeAuthNotifier(const AuthState(currentUser: _testUser));

        await _pumpShell(tester, rec: rec, auth: auth);
        await tester.tap(profileTap());
        await tester.pump();

        expect(
          find.text('Saving the recording. Wait a moment.'),
          findsOneWidget,
        );
        expect(find.text('profile page'), findsNothing);
        expect(find.text('home page'), findsOneWidget);
      },
    );

    testWidgets('the person is a target as tall as the row, edge to edge', (
      tester,
    ) async {
      final rec = _FakeRecordingSessionNotifier(const RecordingState());
      final auth = _FakeAuthNotifier(const AuthState(currentUser: _testUser));

      await _pumpShell(tester, rec: rec, auth: auth);
      final box = tester.getRect(
        find.descendant(
          of: find.ancestor(of: profileTap(), matching: find.byType(Pressable)),
          matching: find.byType(InkWell),
        ),
      );
      expect(box.height, 46);

      await tester.tapAt(box.topCenter + const Offset(0, 1));
      await tester.pumpAndSettle();
      expect(find.text('profile page'), findsOneWidget);
    });

    testWidgets('when idle it opens the profile page', (tester) async {
      final rec = _FakeRecordingSessionNotifier(const RecordingState());
      final auth = _FakeAuthNotifier(const AuthState(currentUser: _testUser));

      await _pumpShell(tester, rec: rec, auth: auth);
      await tester.tap(profileTap());
      await tester.pumpAndSettle();

      expect(find.text('profile page'), findsOneWidget);
    });
  });

  group('the menu marks the section a page was opened from (ENG-3540)', () {
    const admin = User(
      id: 'u1',
      email: 'test@example.com',
      displayName: 'Test User',
      isPlatformAdmin: true,
    );

    GoRouter webRouter(String initial) {
      GoRoute page(String path) => GoRoute(
        path: path,
        builder: (_, _) => Scaffold(body: Center(child: Text('at $path'))),
      );
      return GoRouter(
        initialLocation: initial,
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) =>
                AppShell(navigationShell: shell),
            branches: [
              StatefulShellBranch(
                routes: [
                  page('/home'),
                  page('/project/:id/settings'),
                  page('/project/:id/hours'),
                  page('/project/:id/storytellers'),
                ],
              ),
              StatefulShellBranch(routes: [page('/record')]),
              StatefulShellBranch(
                routes: [
                  page('/recordings'),
                  page('/recording/:id'),
                  page('/recording/:id/trim'),
                  page('/import-file'),
                ],
              ),
              StatefulShellBranch(routes: [page('/profile')]),
              StatefulShellBranch(routes: [page('/admin')]),
            ],
          ),
        ],
      );
    }

    Future<GoRouter> open(
      WidgetTester tester,
      String initial, {
      User user = _testUser,
      Size size = const Size(1280, 810),
    }) async {
      final router = webRouter(initial);
      await _pumpShell(
        tester,
        rec: _FakeRecordingSessionNotifier(const RecordingState()),
        auth: _FakeAuthNotifier(AuthState(currentUser: user)),
        web: true,
        router: router,
      );
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      return router;
    }

    Future<void> go(WidgetTester tester, GoRouter router, String to) async {
      router.go(to);
      await tester.pumpAndSettle();
    }

    Future<void> tapItem(WidgetTester tester, String name) async {
      await tester.tap(find.bySemanticsLabel('$name tab'));
      await tester.pumpAndSettle();
    }

    List<String> marked(WidgetTester tester) => [
      for (final name in ['Home', 'Recordings', 'Administration'])
        if (tester.widgetList(find.bySemanticsLabel('$name tab')).isNotEmpty &&
            tester
                    .getSemantics(find.bySemanticsLabel('$name tab'))
                    .flagsCollection
                    .isSelected ==
                Tristate.isTrue)
          name,
    ];

    const sizes = {
      'menu at 1280': Size(1280, 810),
      'bar at 800': Size(800, 900),
    };

    for (final MapEntry(key: where, value: size) in sizes.entries) {
      group('the $where', () {
        if (size.width >= AppShell.wideBreakpoint) {
          testWidgets('a recording opened by its address marks Recordings', (
            tester,
          ) async {
            await open(tester, '/recording/r1', size: size);
            expect(marked(tester), ['Recordings']);
          });

          testWidgets(
            'from Recordings, a recording, its editor and the import',
            (tester) async {
              final router = await open(tester, '/home', size: size);
              await tapItem(tester, 'Recordings');
              await go(tester, router, '/recording/r1');
              expect(marked(tester), ['Recordings']);
              await go(tester, router, '/recording/r1/trim');
              expect(marked(tester), ['Recordings']);
              await go(tester, router, '/recordings');
              await go(tester, router, '/import-file');
              expect(marked(tester), ['Recordings']);
            },
          );

          testWidgets('the project pages opened by address mark Home', (
            tester,
          ) async {
            final router = await open(
              tester,
              '/project/p1/settings',
              size: size,
            );
            expect(marked(tester), ['Home']);
            await go(tester, router, '/project/p1/hours');
            expect(marked(tester), ['Home']);
          });

          testWidgets(
            'from Home, a recording, a project and its storytellers',
            (tester) async {
              final router = await open(tester, '/home', size: size);
              await go(tester, router, '/recording/r1');
              expect(marked(tester), ['Home']);
              await go(tester, router, '/project/p1/hours');
              expect(marked(tester), ['Home']);
              await go(tester, router, '/project/p1/storytellers');
              expect(marked(tester), ['Home']);
            },
          );

          testWidgets('going back by tap keeps the origin of the page', (
            tester,
          ) async {
            final router = await open(tester, '/home', size: size);
            await go(tester, router, '/project/p1/hours');
            await tapItem(tester, 'Recordings');
            await go(tester, router, '/recording/r1');
            await tapItem(tester, 'Home');
            expect(marked(tester), ['Home']);
            await tapItem(tester, 'Recordings');
            expect(marked(tester), ['Recordings']);
          });
        }

        testWidgets('Home, Recordings and Administration are as today', (
          tester,
        ) async {
          final router = await open(tester, '/home', user: admin, size: size);
          expect(marked(tester), ['Home']);
          await go(tester, router, '/recordings');
          expect(marked(tester), ['Recordings']);
          if (size.width < AppShell.wideBreakpoint) return;
          await go(tester, router, '/admin');
          expect(marked(tester), ['Administration']);
        });
      });
    }

    group('the bar below 1024 px on the web (ENG-3615)', () {
      const narrow = Size(390, 844);
      const inner = [
        '/recording/r1',
        '/recording/r1/trim',
        '/import-file',
        '/project/p1/settings',
        '/project/p1/hours',
        '/profile',
        '/admin',
      ];

      for (final path in inner) {
        testWidgets('$path has no bar at 390', (tester) async {
          await open(tester, path, user: admin, size: narrow);
          expect(find.byType(FloatingNavBar), findsNothing);
          expect(find.textContaining('at /'), findsOneWidget);
        });

        testWidgets('$path has the menu and no bar at 1280', (tester) async {
          await open(tester, path, user: admin);
          expect(find.byType(FloatingNavBar), findsNothing);
          expect(find.byType(WebSidebar), findsOneWidget);
        });
      }

      testWidgets('Home and Recordings keep the bar at 390', (tester) async {
        final router = await open(tester, '/home', size: narrow);
        expect(find.byType(FloatingNavBar), findsOneWidget);
        await go(tester, router, '/recordings');
        expect(find.byType(FloatingNavBar), findsOneWidget);
      });

      testWidgets('a page open at 1280 loses the menu and shows no bar when '
          'narrowed, and is as before when widened', (tester) async {
        await open(tester, '/recording/r1');
        expect(find.byType(WebSidebar), findsOneWidget);

        tester.view.physicalSize = narrow;
        await tester.pumpAndSettle();
        expect(find.byType(WebSidebar), findsNothing);
        expect(find.byType(FloatingNavBar), findsNothing);
        expect(find.textContaining('at /recording'), findsOneWidget);

        tester.view.physicalSize = const Size(1280, 810);
        await tester.pumpAndSettle();
        expect(find.byType(WebSidebar), findsOneWidget);
        expect(find.byType(FloatingNavBar), findsNothing);
        expect(find.textContaining('at /recording'), findsOneWidget);
      });

      testWidgets('the foot of an inner page ends with its own padding', (
        tester,
      ) async {
        late double foot;
        final router = GoRouter(
          initialLocation: '/import-file',
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (context, state, shell) =>
                  AppShell(navigationShell: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(path: '/home', builder: (_, _) => const Text('h')),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/record',
                      builder: (_, _) => const Text('r'),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/recordings',
                      builder: (_, _) => const Text('l'),
                    ),
                    GoRoute(
                      path: '/import-file',
                      builder: (context, _) {
                        foot = AppShell.scrollPaddingFor(context);
                        return const Text('page');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
        await _pumpShell(
          tester,
          rec: _FakeRecordingSessionNotifier(const RecordingState()),
          auth: _FakeAuthNotifier(const AuthState(currentUser: _testUser)),
          web: true,
          router: router,
        );
        tester.view.physicalSize = narrow;
        await tester.pumpAndSettle();

        expect(foot, 40);
      });
    });

    testWidgets('the project pages opened from Administration mark it', (
      tester,
    ) async {
      final router = await open(tester, '/home', user: admin);
      await tapItem(tester, 'Administration');
      await go(tester, router, '/project/p1/hours');
      expect(marked(tester), ['Administration']);
      await tapItem(tester, 'Home');
      expect(marked(tester), ['Home']);
    });

    testWidgets('on Profile the person at the foot is filled, as a row is', (
      tester,
    ) async {
      final router = await open(tester, '/home');
      Color? fill() => tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.ancestor(
                of: find.bySemanticsLabel('Profile of Test User'),
                matching: find.byType(Pressable),
              ),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((p) => p.painter)
          .whereType<HandCutRectPainter>()
          .map((p) => p.fill)
          .firstOrNull;
      final primary = AppColors.of(
        tester.element(find.byType(WebSidebar)),
      ).primary;

      expect(fill(), isNot(primary));
      await go(tester, router, '/profile');
      expect(fill(), primary);
      expect(marked(tester), isEmpty);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Profile of Test User')),
        isSemantics(isSelected: true, isButton: true),
      );
    });
  });

  group('the «Gravar» button of the web menu (ENG-3038)', () {
    Finder gravar() => find.descendant(
      of: find.byType(WebSidebar),
      matching: find.byType(AppButton),
    );
    _FakeAuthNotifier auth() =>
        _FakeAuthNotifier(const AuthState(currentUser: _testUser));

    testWidgets(
      'while a recording is being saved it shows the notice and stays',
      (tester) async {
        final rec = _FakeRecordingSessionNotifier(
          const RecordingState(
            finalizationStage: FinalizationStage.compressingAudio,
          ),
        );

        await _pumpShell(tester, rec: rec, auth: auth());
        await tester.tap(gravar());
        await tester.pump();

        expect(
          find.text('Saving the recording. Wait a moment.'),
          findsOneWidget,
        );
        expect(find.text('record page'), findsNothing);
        expect(find.text('home page'), findsOneWidget);
      },
    );

    testWidgets('with an active project it opens the record page', (
      tester,
    ) async {
      final rec = _FakeRecordingSessionNotifier(const RecordingState());

      await _pumpShell(tester, rec: rec, auth: auth());
      await tester.tap(gravar());
      await tester.pumpAndSettle();

      expect(find.text('record page'), findsOneWidget);
    });

    testWidgets('with no active project it says why and stays', (tester) async {
      final rec = _FakeRecordingSessionNotifier(const RecordingState());

      await _pumpShell(tester, rec: rec, auth: auth(), activeProject: null);
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Record, off: you are not in a project yet'),
        ),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      await tester.tap(gravar());
      await tester.pumpAndSettle();

      expect(find.text('record page'), findsNothing);
      expect(find.text('home page'), findsOneWidget);
    });

    testWidgets(
      'it is 204 × 52 on a desktop browser too',
      (tester) async {
        final rec = _FakeRecordingSessionNotifier(const RecordingState());

        await _pumpShell(tester, rec: rec, auth: auth());

        expect(tester.getSize(gravar()), const Size(204, 52));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('sign-out from the web menu (G1)', () {
    for (final (how, recording) in [
      ('recording', const RecordingState(isRecording: true)),
      ('paused', const RecordingState(isRecording: true, isPaused: true)),
    ]) {
      testWidgets(
        '$how, «Log Out» says to finish first and signs nothing out',
        (tester) async {
          final rec = _FakeRecordingSessionNotifier(recording);
          final auth = _FakeAuthNotifier(
            const AuthState(currentUser: _testUser),
          );

          await _pumpShell(tester, rec: rec, auth: auth);
          await tester.tap(find.bySemanticsLabel('Log Out'));
          await tester.pumpAndSettle();

          expect(find.text(_finishFirst), findsOneWidget);
          expect(auth._logoutCallCount, 0);
          expect(rec._discardCallCount, 0);
          expect(find.text('login page'), findsNothing);
        },
      );
    }

    testWidgets(
      'logout when no recording is in progress logs out immediately',
      (tester) async {
        final rec = _FakeRecordingSessionNotifier(const RecordingState());
        final auth = _FakeAuthNotifier(const AuthState(currentUser: _testUser));

        await _pumpShell(tester, rec: rec, auth: auth);

        await tester.tap(find.bySemanticsLabel('Log Out'));
        await tester.pumpAndSettle();

        expect(auth._logoutCallCount, 1);
        expect(find.text('login page'), findsOneWidget);
      },
    );

    testWidgets('with recordings kept, «Log Out» warns before signing out', (
      tester,
    ) async {
      final rec = _FakeRecordingSessionNotifier(const RecordingState());
      final auth = _FakeAuthNotifier(const AuthState(currentUser: _testUser));
      await _pumpShell(tester, rec: rec, auth: auth, unsent: 2);

      await tester.tap(find.bySemanticsLabel('Log Out'));
      await tester.pumpAndSettle();

      expect(find.text('There are still recordings on this device'), findsOne);
      expect(auth._logoutCallCount, 0);

      await tester.tap(find.text('Log out anyway'));
      await tester.pumpAndSettle();

      expect(auth._logoutCallCount, 1);
      expect(find.text('login page'), findsOneWidget);
    });
  });
}

class _Busy extends SaveRecordingNotifier {
  _Busy(this._busy);
  final SaveRecordingState _busy;

  @override
  SaveRecordingState build(RecordingResult arg) => _busy;
}

Future<RecordingResult> _seedFinishedRecording(
  AppDatabase db,
  String docs,
) async {
  final sessions = RecordingSessionRepository(db);
  final audio = '$docs/recording_waiting.m4a';
  File(audio).createSync();
  await sessions.insertSession(
    RecordingSessionsCompanion.insert(
      id: 'waiting',
      userId: Value(_testUser.id),
      projectId: _project.id,
      genreId: 'g1',
      startedAt: DateTime(2026, 12, 7),
    ),
  );
  await sessions.completeWithFinalizedAudio(
    'waiting',
    filePath: audio,
    durationSeconds: 5,
  );
  return RecordingResult(
    filePath: audio,
    durationSeconds: 5,
    sessionId: 'waiting',
  );
}

Future<void> _openKeptThenGoHome(
  WidgetTester tester,
  ProviderContainer app,
) async {
  await _openKept(tester, app);
  app.read(pendingRecoveryProvider.notifier).state = null;
  app.read(routerProvider).go('/home');
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _openKept(WidgetTester tester, ProviderContainer app) async {
  const kept = RecordingResult(
    filePath: '/kept.m4a',
    durationSeconds: 45,
    sessionId: 'kept',
  );
  app.read(pendingRecoveryProvider.notifier).state = const PendingRecovery(
    result: kept,
    sessionId: 'kept',
    genreId: kUnclassifiedGenreId,
    subcategoryId: kUnclassifiedSubcategoryId,
  );
  app.read(routerProvider).go('/recovery-confirm');
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}
