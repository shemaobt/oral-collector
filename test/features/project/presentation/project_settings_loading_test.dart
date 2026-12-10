import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/home/presentation/widgets/home_not_loaded.dart';
import 'package:oral_collector/features/project/data/project_cache.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_member.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/entities/project_update.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/project_settings_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';
import 'package:oral_collector/shared/utils/format.dart';
import 'package:oral_collector/shared/widgets/empty_state.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/text_scale.dart';
import '../../../support/wide_page.dart';

final _l10n = AppLocalizationsPt();

const _offlineTitle = 'Sem internet';
const _offlineBody = 'O projeto abre quando a internet voltar.';
const _retry = 'Tentar de novo';

const _held = Project(
  id: 'p1',
  name: 'Held Name',
  languageId: 'l1',
  languageName: 'Kaingang',
  description: 'Held description',
  recordingCount: 7,
  totalDurationSeconds: 4200,
  storytellerCount: 4,
);

Project _fromServer(String name) => Project(
  id: 'p1',
  name: name,
  languageId: 'l1',
  description: 'Held description',
);

class _Repo implements ProjectRepository {
  String name = 'Held Name';
  Completer<void>? projectGate;
  Completer<void>? membersGate;
  bool unreachable = false;

  @override
  Future<Project> getProject(String id) async {
    final answer = _fromServer(name);
    await projectGate?.future;
    if (unreachable) throw const NetworkException();
    return answer;
  }

  @override
  Future<ProjectStats> getProjectStats(String projectId) async =>
      throw const ServerException(statusCode: 500);

  @override
  Future<List<ProjectMember>> listMembers(String projectId) async {
    await membersGate?.future;
    return const [];
  }

  @override
  Future<Project> updateProject(String id, ProjectUpdate update) async {
    name = update.name ?? name;
    return _fromServer(name);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _Cache implements ProjectCache {
  _Cache(this.projects);

  List<Project> projects;

  @override
  Future<ProjectCacheSnapshot?> read() async =>
      ProjectCacheSnapshot(projects: projects, languages: const <Language>[]);

  @override
  Future<void> write(List<Project> written, List<Language> languages) async {
    projects = written;
  }
}

class _Sync extends SyncNotifier {
  _Sync(this._online);

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online, connectivityKnown: true);

  void comeBack() => state = state.copyWith(isOnline: true);
}

class _Role extends RoleNotifier {
  @override
  RoleState build() => const RoleState();

  void becomeManager() =>
      state = const RoleState(projectRoles: {'p1': 'manager'});

  @override
  Future<void> fetchRoleForProject(String projectId) async {}
}

late _Repo _repo;
late _Cache _cache;

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool online = true,
  bool held = true,
  bool admin = false,
  double? width,
}) async {
  _cache = _Cache(held ? [_held] : []);
  final container = ProviderContainer(
    overrides: [
      projectRepositoryProvider.overrideWithValue(_repo),
      projectCacheProvider.overrideWithValue(_cache),
      syncNotifierProvider.overrideWith(() => _Sync(online)),
      roleNotifierProvider.overrideWith(_Role.new),
      isPlatformAdminProvider.overrideWithValue(admin),
    ],
  );
  addTearDown(container.dispose);
  container.read(projectNotifierProvider);
  await tester.pump();
  tester.view.physicalSize = kPhoneSize * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (width != null) wideWindow(tester, width);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: width == null
            ? const ProjectSettingsScreen(projectId: 'p1')
            : const BesideMenu(child: ProjectSettingsScreen(projectId: 'p1')),
      ),
    ),
  );
  await _settle(tester);
  return container;
}

void _expectHeldPage() {
  expect(find.text('Held Name'), findsOneWidget);
  expect(find.text('Kaingang'), findsOneWidget);
  expect(find.text('Held description'), findsOneWidget);
  expect(find.bySemanticsLabel('7'), findsOneWidget);
  expect(
    find.bySemanticsLabel(spokenHoursMinutes(_l10n, 4200)),
    findsOneWidget,
  );
  expect(find.text(_offlineTitle), findsNothing);
  expect(find.byType(CircularProgressIndicator), findsNothing);
}

void main() {
  setUp(() {
    _repo = _Repo();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('the held project shows while the server has not answered', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _repo.projectGate = Completer();
    _repo.membersGate = Completer();
    await _pump(tester);

    _expectHeldPage();
    expect(find.byType(StillRows), findsOneWidget);
    expect(find.text(_l10n.projectSettings_teamEmpty), findsNothing);
    semantics.dispose();
  });

  testWidgets('with no internet the held project shows, then its team', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final container = await _pump(tester, online: false);

    _expectHeldPage();
    expect(find.text(_l10n.projectSettings_teamOffline), findsOneWidget);
    expect(find.text(_l10n.projectSettings_teamEmpty), findsNothing);

    (container.read(syncNotifierProvider.notifier) as _Sync).comeBack();
    await _settle(tester);

    expect(find.text(_l10n.projectSettings_teamEmpty), findsOneWidget);
    expect(find.text(_l10n.projectSettings_teamOffline), findsNothing);
    semantics.dispose();
  });

  testWidgets('nothing held and no internet: retry stays, then loads', (
    tester,
  ) async {
    _repo.unreachable = true;
    await _pump(tester, online: false, held: false);

    expect(find.text(_offlineTitle), findsOneWidget);
    expect(find.text(_offlineBody), findsOneWidget);

    await tester.tap(find.text(_retry));
    await _settle(tester);
    expect(find.text(_offlineTitle), findsOneWidget);

    _repo.unreachable = false;
    await tester.tap(find.text(_retry));
    await _settle(tester);
    expect(find.text('Held Name'), findsOneWidget);
    expect(find.text(_offlineTitle), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  for (final (name, online, state) in [
    ('offline', false, EmptyState),
    ('failed', true, HomeNotLoaded),
  ]) {
    for (final (width, start, end) in wideFrame) {
      testWidgets('at $width px the $name page runs from $start to $end', (
        tester,
      ) async {
        _repo.unreachable = true;
        await _pump(tester, online: online, held: false, width: width);

        final shown = tester.getRect(find.byType(state));
        expect((shown.left, shown.right), (start, end));
        await tester.pump(const Duration(seconds: 10));
      });
    }
  }

  testWidgets('nothing held: the internet returning loads the page', (
    tester,
  ) async {
    final container = await _pump(tester, online: false, held: false);
    expect(find.text(_offlineTitle), findsOneWidget);
    expect(find.text('Held Name'), findsNothing);

    (container.read(syncNotifierProvider.notifier) as _Sync).comeBack();
    await _settle(tester);

    expect(find.text('Held Name'), findsOneWidget);
  });

  testWidgets('nothing held and a failed read: says so, retry loads', (
    tester,
  ) async {
    _repo.unreachable = true;
    await _pump(tester, held: false);

    expect(find.text('Não deu para carregar o projeto.'), findsOneWidget);
    expect(find.byType(StillRows), findsNothing);
    expect(find.text(_offlineTitle), findsNothing);

    _repo.unreachable = false;
    await tester.tap(find.text(_retry));
    await _settle(tester);

    expect(find.text('Held Name'), findsOneWidget);
    expect(find.text('Não deu para carregar o projeto.'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('nothing held and the server silent: still shapes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _repo.projectGate = Completer();
    _repo.membersGate = Completer();
    await _pump(tester, held: false);

    expect(find.byType(StillRows), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(_l10n.common_loading)),
      findsNWidgets(3),
    );
    expect(find.text(_offlineTitle), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    semantics.dispose();
  });

  testWidgets('numbers that never arrive show a dash, never a zero', (
    tester,
  ) async {
    final container = await _pump(tester, held: false);
    final sync = container.read(syncNotifierProvider.notifier) as _Sync;

    for (var ask = 0; ask < 2; ask++) {
      expect(find.text('—'), findsNWidgets(4));
      expect(find.text('0'), findsNothing);
      expect(find.text(_l10n.projectPage_incomplete), findsOneWidget);
      sync.state = sync.state.copyWith(isOnline: false);
      sync.comeBack();
      await _settle(tester);
    }
  });

  testWidgets("the server's name wins on the page and on the phone", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _repo.name = 'Server Name';
    final container = await _pump(tester);

    expect(find.text('Server Name'), findsOneWidget);
    expect(find.text('Held Name'), findsNothing);
    expect(find.text('Kaingang'), findsOneWidget);
    expect(find.bySemanticsLabel('7'), findsOneWidget);
    expect(
      container.read(projectNotifierProvider).projects.single.name,
      'Server Name',
    );
    expect(_cache.projects.single.name, 'Server Name');
    semantics.dispose();
  });

  testWidgets('a name saved while the server is asked is not undone', (
    tester,
  ) async {
    final gate = _repo.projectGate = Completer();
    final container = await _pump(tester, admin: true);
    _repo.projectGate = null;

    await tester.tap(find.text(_l10n.projectSettings_edit));
    await _settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Saved Name');
    await tester.tap(find.text(_l10n.common_save));
    await _settle(tester);
    gate.complete();
    await _settle(tester);

    expect(find.text('Saved Name'), findsOneWidget);
    expect(
      container.read(projectNotifierProvider).projects.single.name,
      'Saved Name',
    );
    expect(_cache.projects.single.name, 'Saved Name');
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a role that arrives after the page brings «Editar»', (
    tester,
  ) async {
    final container = await _pump(tester, online: false);
    expect(find.text(_l10n.projectSettings_edit), findsNothing);

    (container.read(roleNotifierProvider.notifier) as _Role).becomeManager();
    await _settle(tester);

    expect(find.text(_l10n.projectSettings_edit), findsOneWidget);
  });
}
