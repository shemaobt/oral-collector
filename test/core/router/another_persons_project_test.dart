import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/router_app.dart';

class _Accounts implements AuthRepository {
  @override
  Future<({User user, String accessToken, String refreshToken})> login(
    String email,
    String password,
  ) async => (
    user: User(id: email, email: email, isPlatformAdmin: false),
    accessToken: 'access',
    refreshToken: 'refresh',
  );

  @override
  Future<({String accessToken, String refreshToken})> refreshToken(
    String refreshToken,
  ) => throw const UnauthorizedException();

  @override
  Future<void> logout(String refreshToken) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _SavedOnly extends ProjectNotifier {
  @override
  Future<void> fetchProjects() async {}
}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}

  @override
  void computeTotals() {}
}

Future<ProviderContainer> _load(WidgetTester tester, String at) => pumpApp(
  tester,
  at: at,
  auth: AuthNotifier.new,
  overrides: [
    isWebPlatformProvider.overrideWithValue(true),
    authRepositoryProvider.overrideWithValue(_Accounts()),
    projectNotifierProvider.overrideWith(_SavedOnly.new),
    homeNotifierProvider.overrideWith(_QuietHome.new),
  ],
);

Future<void> _signIn(
  WidgetTester tester,
  ProviderContainer app,
  String email,
) async {
  await app.read(authNotifierProvider.notifier).login(email, 'password1');
  await settle(tester);
}

Future<ProviderContainer> _afterAnaUsedTheApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final app = await _load(tester, '/login');
  await _signIn(tester, app, 'ana@x.y');
  await app.read(projectCacheProvider).write([project], []);
  await app.read(projectNotifierProvider.notifier).setActiveProject(project);
  await settle(tester);
  return app;
}

Future<ProviderContainer> _reloadAtRecord(
  WidgetTester tester,
  ProviderContainer app,
) async {
  await tester.pumpWidget(const SizedBox());
  app.dispose();
  return _load(tester, '/record');
}

void main() {
  final ends = <String, Future<void> Function(AuthNotifier)>{
    'signs out': (auth) => auth.logout(),
    'loses the session': (auth) => auth.handleUnauthorized(),
  };

  for (final MapEntry(key: how, value: end) in ends.entries) {
    testWidgets('when one person $how, the next gets none of their project', (
      tester,
    ) async {
      final app = await _afterAnaUsedTheApp(tester);
      await end(app.read(authNotifierProvider.notifier));
      await settle(tester);

      await _signIn(tester, app, 'bia@x.y');

      expect(app.read(projectNotifierProvider).activeProject, isNull);
      expect(app.read(projectNotifierProvider).projects, isEmpty);
    });
  }

  testWidgets('the same person signing in again keeps their project', (
    tester,
  ) async {
    final app = await _afterAnaUsedTheApp(tester);
    await app.read(authNotifierProvider.notifier).logout();
    await settle(tester);

    await _signIn(tester, app, 'ana@x.y');

    expect(app.read(projectNotifierProvider).activeProject?.id, project.id);
  });

  for (final (email, path, projectId) in [
    ('bia@x.y', '/home', null),
    ('ana@x.y', '/record', project.id),
  ]) {
    testWidgets('after Ana signed out, $email signing in from /record lands '
        'on $path', (tester) async {
      var app = await _afterAnaUsedTheApp(tester);
      await app.read(authNotifierProvider.notifier).logout();
      app = await _reloadAtRecord(tester, app);

      await _signIn(tester, app, email);

      expect(
        app.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
        path,
      );
      expect(app.read(projectNotifierProvider).activeProject?.id, projectId);
      expect(
        find.text('Tap to Record'),
        path == '/record' ? findsOneWidget : findsNothing,
      );
    });
  }
}
