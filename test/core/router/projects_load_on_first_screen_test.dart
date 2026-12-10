import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/home/presentation/home_screen.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_notifier.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_state.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/router_app.dart';

class _Server implements ProjectRepository {
  _Server({this.fails = false});

  final bool fails;
  final gate = Completer<void>();
  var reads = 0;

  @override
  Future<List<Project>> listProjects() async {
    reads++;
    await gate.future;
    if (fails) throw const NetworkException();
    return const [project];
  }

  @override
  Future<List<Language>> listLanguages() async => const [];

  @override
  Future<Project> getProject(String id) async => project;

  @override
  Future<ProjectStats> getProjectStats(String projectId) async =>
      const ProjectStats();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _Connection extends OnlineSync {
  @override
  SyncState build() => const SyncState();

  void arrive() => state = state.copyWith(isOnline: true);
}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}

  @override
  void computeTotals() {}
}

class _NoInvites extends InviteNotifier {
  @override
  InviteState build() => const InviteState();

  @override
  Future<void> fetchInvites() async {}
}

Future<ProviderContainer> _open(
  WidgetTester tester,
  String at,
  _Server server, {
  List<Override> also = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  final app = await pumpApp(
    tester,
    at: at,
    settled: false,
    overrides: [
      isWebPlatformProvider.overrideWithValue(true),
      projectNotifierProvider.overrideWith(ProjectNotifier.new),
      projectRepositoryProvider.overrideWithValue(server),
      homeNotifierProvider.overrideWith(_QuietHome.new),
      inviteNotifierProvider.overrideWith(_NoInvites.new),
      roleNotifierProvider.overrideWith(FakeRoleNotifier.new),
      ...also,
    ],
  );
  await tester.pump();
  return app;
}

Future<void> _answer(WidgetTester tester, _Server server) async {
  server.gate.complete();
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

void main() {
  for (final at in [
    '/recordings',
    '/recording/r1',
    '/project/p1/settings',
    '/record',
  ]) {
    testWidgets('the projects are read when $at is the first screen', (
      tester,
    ) async {
      final server = _Server();
      final app = await _open(tester, at, server);
      await _answer(tester, server);

      expect(app.read(projectNotifierProvider).activeProject?.id, project.id);
    });
  }

  testWidgets('Recordings opened first fills its list with no visit to Home', (
    tester,
  ) async {
    final server = _Server();
    await _open(tester, '/recordings', server);
    await _answer(tester, server);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.text(serverRecording.title!), findsOneWidget);
  });

  testWidgets('Home opened first reads the projects once', (tester) async {
    final server = _Server();
    await _open(tester, '/home', server);
    await _answer(tester, server);

    expect(server.reads, 1);
  });

  testWidgets('Recordings opened first and failing offers to retry', (
    tester,
  ) async {
    final server = _Server(fails: true);
    await _open(tester, '/recordings', server);
    await _answer(tester, server);
    await tester.pumpAndSettle();

    expect(find.byType(RecordingsListScreen), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Recordings opened offline reads the projects once online', (
    tester,
  ) async {
    final server = _Server();
    final app = await _open(
      tester,
      '/recordings',
      server,
      also: [syncNotifierProvider.overrideWith(_Connection.new)],
    );
    expect(server.reads, 0);

    (app.read(syncNotifierProvider.notifier) as _Connection).arrive();
    await _answer(tester, server);

    expect(app.read(projectNotifierProvider).activeProject?.id, project.id);
  });
}
