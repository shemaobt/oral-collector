import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/reset_password_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/kit_catalogue/presentation/kit_catalogue_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/project/presentation/notifiers/project_notifier.dart';
import '../../features/project/presentation/project_hours_screen.dart';
import '../../features/project/presentation/project_settings_screen.dart';
import '../../features/recording/domain/entities/review_pendency.dart';
import '../../features/recording/presentation/divide_screen.dart';
import '../../features/recording/presentation/file_import_screen.dart';
import '../../features/recording/presentation/microphone_blocked_screen.dart';
import '../../features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import '../../features/recording/presentation/notifiers/recording_session_notifier.dart';
import '../../features/recording/presentation/notifiers/recording_session_state.dart';
import '../../features/recording/presentation/parts_screen.dart';
import '../../features/recording/presentation/recording_detail_screen.dart';
import '../../features/recording/presentation/recording_flow_screen.dart';
import '../../features/recording/presentation/recordings_list_screen.dart';
import '../../features/recording/presentation/recovery_confirm_screen.dart';
import '../../features/recording/presentation/trim_editor_screen.dart';
import '../../features/recording/presentation/widgets/finish_recording_first.dart';
import '../../features/storyteller/presentation/storyteller_form_location.dart';
import '../../features/storyteller/presentation/storyteller_form_screen.dart';
import '../../features/storyteller/presentation/storytellers_list_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_shell/tab_fade.dart';
import '../../shared/widgets/back_to_origin.dart';
import '../auth/auth_notifier.dart';
import '../config/recording_config.dart';
import 'tab_visits.dart';

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen<bool>(
      authNotifierProvider.select((auth) => auth.isAuthenticated),
      (_, isSignedIn) {
        if (!isSignedIn) _sessionEnded = true;
        notifyListeners();
      },
    );
  }

  final Ref _ref;
  bool _sessionEnded = false;

  bool get sessionEnded => _sessionEnded;

  bool get isAuthenticated => _ref.read(authNotifierProvider).isAuthenticated;
}

final _routerNotifierProvider = Provider<_RouterNotifier>((ref) {
  return _RouterNotifier(ref);
});

final isReleaseBuildProvider = Provider<bool>((_) => kReleaseMode);

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.read(_routerNotifierProvider);
  late final GoRouter router;

  router = GoRouter(
    initialLocation: '/home',
    refreshListenable: notifier,
    redirect: (context, state) {
      if (state.uri.scheme == RecordingConfig.liveActivityUrlScheme) {
        final currentPath = router.routerDelegate.currentConfiguration.uri.path;
        return currentPath.isEmpty ? '/home' : currentPath;
      }

      final isLoggedIn = notifier.isAuthenticated;
      final location = state.matchedLocation;
      final isAuthRoute = _authRoutes.contains(location.toLowerCase());

      if (!isLoggedIn && !isAuthRoute) {
        return notifier.sessionEnded ? '/login' : _signInFrom(state.uri);
      }
      if (isLoggedIn && isAuthRoute) {
        return notifier.sessionEnded ? '/home' : _returnAddress(state.uri);
      }
      return _waitForRecording(ref, router, state);
    },
    routes: _routesFor(
      ref,
      isWeb: ref.read(isWebPlatformProvider),
      isRelease: ref.read(isReleaseBuildProvider),
    ),
  );

  return router;
});

const _authRoutes = {
  '/login',
  '/signup',
  '/forgot-password',
  '/reset-password',
};

bool _isPlaceToReturnTo(Uri address) {
  final screen = address.path
      .split('/')
      .firstWhere((segment) => segment.isNotEmpty, orElse: () => '');
  return screen.isNotEmpty && !_authRoutes.contains('/${screen.toLowerCase()}');
}

String _signInFrom(Uri opened) => Uri(
  path: '/login',
  queryParameters: opened.path != '/home' && _isPlaceToReturnTo(opened)
      ? {'from': '$opened'}
      : null,
).toString();

String _returnAddress(Uri signIn) {
  final from = Uri.tryParse(signIn.queryParameters['from'] ?? '');
  final address = '$from';
  final isInApp = address.startsWith('/') && !address.startsWith('//');
  return from != null && isInApp && _isPlaceToReturnTo(from)
      ? address
      : '/home';
}

const _waitsForRecording = {
  '/import-file',
  '/recording/:id/trim',
  '/recording/:id/trim/divide',
  '/recording/:id/trim/divide/parts',
};

String? _waitForRecording(Ref ref, GoRouter router, GoRouterState state) {
  if (!_waitsForRecording.contains(state.fullPath)) return null;
  if (!ref.read(recordingSessionNotifierProvider).isInProgress) return null;
  final here = router.routerDelegate.currentConfiguration.uri.toString();
  if (here == state.uri.toString()) return null;
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => showFinishRecordingFirst(router, ref.read),
  );
  if (here.startsWith('/recording')) return here;
  return state.fullPath == '/import-file'
      ? '/recordings'
      : '/recording/${state.pathParameters['id']}';
}

String? _homeWithoutProject(Ref ref) =>
    ref.read(projectNotifierProvider).activeProject != null ? null : '/home';

GoRouterRedirect _requireActiveProject(Ref ref) => (context, state) {
  final projects = ref.read(projectNotifierProvider);
  if (projects.activeProject != null || projects.cacheRead) {
    return _homeWithoutProject(ref);
  }
  return ref
      .read(projectNotifierProvider.notifier)
      .waitForCache()
      .then((_) => _homeWithoutProject(ref));
};

List<RouteBase> _routesFor(
  Ref ref, {
  required bool isWeb,
  required bool isRelease,
}) => [
  GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
  GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
  GoRoute(
    path: '/forgot-password',
    builder: (context, state) => const ForgotPasswordScreen(),
  ),
  GoRoute(
    path: '/reset-password',
    builder: (context, state) =>
        ResetPasswordScreen(token: state.uri.queryParameters['token']),
  ),

  if (!isRelease)
    GoRoute(
      path: '/kit',
      builder: (context, state) => const KitCatalogueScreen(),
    ),

  GoRoute(
    path: '/new-storyteller/:projectId',
    builder: (context, state) => _storytellerForm(state),
  ),

  if (!isWeb) ...[
    GoRoute(
      path: '/microphone-blocked',
      builder: (context, state) => const MicrophoneBlockedScreen(),
    ),
    GoRoute(
      path: '/record',
      redirect: _requireActiveProject(ref),
      builder: (context, state) => _recordingScreen(state),
    ),
    GoRoute(
      path: '/recording/:id',
      builder: (context, state) => _recordingDetail(state),
    ),
    GoRoute(
      path: '/recording/:id/trim',
      builder: (context, state) =>
          TrimEditorScreen(recordingId: state.pathParameters['id'] ?? ''),
      routes: [
        GoRoute(
          path: 'divide',
          builder: (context, state) =>
              DivideScreen(recordingId: state.pathParameters['id'] ?? ''),
          routes: [
            GoRoute(
              path: 'parts',
              builder: (context, state) =>
                  PartsScreen(recordingId: state.pathParameters['id'] ?? ''),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/import-file',
      redirect: _requireActiveProject(ref),
      builder: (context, state) {
        final extra = state.extra;
        return FileImportScreen(
          initialFiles: extra is List<XFile> ? extra : null,
        );
      },
    ),
    GoRoute(
      path: '/project/:id/settings',
      builder: (context, state) =>
          ProjectSettingsScreen(projectId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/project/:id/hours',
      builder: (context, state) =>
          ProjectHoursScreen(projectId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/project/:projectId/storytellers',
      builder: (context, state) => StorytellersListScreen(
        projectId: state.pathParameters['projectId'] ?? '',
      ),
    ),
    GoRoute(
      path: '/project/:projectId/storytellers/new',
      builder: (context, state) => _storytellerForm(state),
    ),
    GoRoute(
      path: '/project/:projectId/storytellers/:storytellerId/edit',
      builder: (context, state) => _storytellerForm(state),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    ..._profileRoutes(),
  ],

  StatefulShellRoute(
    builder: (context, state, navigationShell) =>
        BackToOrigin(child: AppShell(navigationShell: navigationShell)),
    navigatorContainerBuilder: (context, navigationShell, children) =>
        TabFade(currentIndex: navigationShell.currentIndex, children: children),
    branches: [
      for (final tab in ShellTab.values)
        if (isWeb || (tab != ShellTab.profile && tab != ShellTab.admin))
          StatefulShellBranch(
            routes: switch (tab) {
              ShellTab.home => _homeRoutes(isWeb: isWeb),
              ShellTab.record => _recordRoutes(ref, isWeb: isWeb),
              ShellTab.recordings => _recordingsRoutes(ref, isWeb: isWeb),
              ShellTab.profile => _profileRoutes(),
              ShellTab.admin => _adminRoutes(),
            },
          ),
    ],
  ),
];

Widget _freshOnEveryEntry(GoRouterState state, Widget page) => Builder(
  builder: (context) => KeyedSubtree(
    key: ValueKey((TabVisits.of(context, ShellTab.record), state.uri)),
    child: page,
  ),
);

List<RouteBase> _homeRoutes({required bool isWeb}) => [
  GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
  if (isWeb) ...[
    GoRoute(
      path: '/project/:id/settings',
      builder: (context, state) =>
          ProjectSettingsScreen(projectId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/project/:id/hours',
      builder: (context, state) =>
          ProjectHoursScreen(projectId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/project/:projectId/storytellers',
      builder: (context, state) => StorytellersListScreen(
        projectId: state.pathParameters['projectId'] ?? '',
      ),
    ),
    GoRoute(
      path: '/project/:projectId/storytellers/new',
      builder: (context, state) => _storytellerForm(state),
    ),
    GoRoute(
      path: '/project/:projectId/storytellers/:storytellerId/edit',
      builder: (context, state) => _storytellerForm(state),
    ),
  ],
];

Widget _storytellerForm(GoRouterState state) => StorytellerFormScreen(
  projectId: state.pathParameters['projectId'] ?? '',
  storytellerId: state.pathParameters['storytellerId'],
  fromProjectPage: openedFromProjectPage(state.uri),
);

Widget _recordingDetail(GoRouterState state) => RecordingDetailScreen(
  recordingId: state.pathParameters['id'] ?? '',
  openFicha: state.uri.queryParameters['open'] == 'ficha',
);

Widget _recordingScreen(GoRouterState state) {
  final extra = state.extra;
  return RecordingFlowScreen(stopped: extra is RecordingResult ? extra : null);
}

List<RouteBase> _recordRoutes(Ref ref, {required bool isWeb}) => [
  if (isWeb)
    GoRoute(
      path: '/record',
      redirect: (context, state) =>
          ref.read(recordingSessionNotifierProvider).isInProgress
          ? null
          : _requireActiveProject(ref)(context, state),
      builder: (context, state) =>
          _freshOnEveryEntry(state, _recordingScreen(state)),
    ),
  GoRoute(
    path: '/recovery-confirm',
    redirect: (context, state) =>
        _homeWithoutProject(ref) ??
        (ref.read(pendingRecoveryProvider) == null ? '/home' : null),
    builder: (context, state) =>
        _freshOnEveryEntry(state, const RecoveryConfirmScreen()),
  ),
];

List<RouteBase> _recordingsRoutes(Ref ref, {required bool isWeb}) => [
  GoRoute(
    path: '/recordings',
    builder: (context, state) => RecordingsListScreen(
      initialGenreId: state.uri.queryParameters['genreId'],
      initialSubcategoryId: state.uri.queryParameters['subcategoryId'],
      initialStorytellerId: state.uri.queryParameters['storytellerId'],
      // Resolved here, not passed on as a raw string: an unknown code
      // answers null and the list simply opens unfiltered, rather than
      // sending the server something it would refuse with a 422.
      initialMissing: state.uri.queryParameters['view'] == 'missing',
      initialReviewFlag: pendencyKindForCode(
        state.uri.queryParameters['reviewFlag'] ?? '',
      ),
    ),
  ),
  if (isWeb) ...[
    GoRoute(
      path: '/import-file',
      redirect: _requireActiveProject(ref),
      builder: (context, state) {
        final extra = state.extra;
        return FileImportScreen(
          initialFiles: extra is List<XFile> ? extra : null,
        );
      },
    ),
    GoRoute(
      path: '/recording/:id',
      builder: (context, state) => _recordingDetail(state),
    ),
    GoRoute(
      path: '/recording/:id/trim',
      builder: (context, state) =>
          TrimEditorScreen(recordingId: state.pathParameters['id'] ?? ''),
    ),
  ],
];

List<RouteBase> _profileRoutes() => [
  GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
];

List<RouteBase> _adminRoutes() => [
  GoRoute(
    path: '/admin',
    builder: (context, state) => const AdminDashboardScreen(),
  ),
];
