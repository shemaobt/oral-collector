import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/home/presentation/widgets/project_switcher_sheet.dart';
import 'package:oral_collector/features/project/data/project_cache.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_rule.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../support/text_scale.dart';

const _p1 = Project(
  id: 'p1',
  name: 'Kaingang · Rute',
  languageId: 'l1',
  languageName: 'Kaingang',
);
const _p2 = Project(id: 'p2', name: 'Guarani', languageId: 'l2');
const _p3 = Project(id: 'p3', name: 'Xokleng', languageId: 'l3');

class _Held extends ProjectNotifier {
  _Held(this._held);

  final ProjectState _held;

  @override
  ProjectState build() => _held;
}

class _Recording extends RecordingSessionNotifier {
  _Recording(this._held);

  final RecordingState _held;

  @override
  RecordingState build() => _held;
}

class _Online extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
}

class _Offline extends SyncNotifier {
  @override
  SyncState build() => const SyncState(connectivityKnown: true);
}

class _Server implements ProjectRepository {
  _Server(this.listed);

  final List<Project> listed;
  bool down = false;
  Completer<void>? hold;

  @override
  Future<List<Project>> listProjects() async {
    if (hold case final held?) await held.future;
    if (down) throw const ServerException(statusCode: 503);
    return List.of(listed);
  }

  @override
  Future<List<Language>> listLanguages() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _Device implements ProjectCache {
  _Device(this.held);

  final List<Project> held;

  @override
  Future<ProjectCacheSnapshot?> read() async =>
      ProjectCacheSnapshot(projects: held, languages: const []);

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {}
}

class _Client extends Mock implements AuthenticatedClient {}

class _Manager extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'u1', email: 'm@x.org', isPlatformAdmin: false),
  );
}

Future<ProviderContainer> _openSheet(
  WidgetTester tester, {
  ProjectState held = const ProjectState(
    projects: [_p1, _p2],
    activeProject: _p1,
  ),
  bool canCreate = false,
  List<Override>? roles,
  RecordingState recording = const RecordingState(),
  VoidCallback? onNewProject,
  _Server? server,
  List<Project> onDevice = const [],
  bool online = false,
  bool offline = false,
  bool settle = true,
  bool warm = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  await pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    overrides: [
      if (server == null)
        projectNotifierProvider.overrideWith(() => _Held(held))
      else ...[
        projectRepositoryProvider.overrideWithValue(server),
        projectCacheProvider.overrideWithValue(_Device(onDevice)),
      ],
      if (online) syncNotifierProvider.overrideWith(_Online.new),
      if (offline) syncNotifierProvider.overrideWith(_Offline.new),
      recordingSessionNotifierProvider.overrideWith(
        () => _Recording(recording),
      ),
      ...roles ?? [canCreateProjectProvider.overrideWithValue(canCreate)],
    ],
    routerConfig: GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => TextButton(
            onPressed: () => showAppSheet<void>(
              context: context,
              builder: (_) =>
                  ProjectSwitcherSheet(onNewProject: onNewProject ?? () {}),
            ),
            child: const Text('open'),
          ),
        ),
        GoRoute(
          path: '/project/:id/settings',
          builder: (_, route) => Text('page ${route.pathParameters['id']}'),
        ),
      ],
    ),
  );
  if (warm) {
    ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    ).read(projectNotifierProvider);
    await tester.pump();
  }
  await tester.tap(find.text('open'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
}

void main() {
  for (final (label, chosen) in [
    ('Guarani', _p2),
    ('Kaingang · Rute, Kaingang', _p1),
  ]) {
    testWidgets(
      'a tap on "$label" closes the sheet and ${chosen.id} is active',
      (tester) async {
        final container = await _openSheet(tester);
        await tester.tap(find.bySemanticsLabel(label));
        await tester.pumpAndSettle();

        expect(find.text('Trocar projeto'), findsNothing);
        expect(container.read(projectNotifierProvider).activeProject, chosen);
      },
    );
  }

  for (final (how, recording) in [
    ('recording', const RecordingState(isRecording: true)),
    ('paused', const RecordingState(isRecording: true, isPaused: true)),
  ]) {
    testWidgets('$how, a tap on «Guarani» keeps p1 active and says to finish '
        'first', (tester) async {
      final container = await _openSheet(tester, recording: recording);
      await tester.tap(find.bySemanticsLabel('Guarani'));
      await tester.pumpAndSettle();

      expect(container.read(projectNotifierProvider).activeProject, _p1);
      expect(find.text('Você está gravando. Termine antes.'), findsOneWidget);
    });

    testWidgets('$how, «Novo projeto» opens nothing and says to finish first', (
      tester,
    ) async {
      var opened = 0;
      await _openSheet(
        tester,
        canCreate: true,
        recording: recording,
        onNewProject: () => opened++,
      );
      await tester.tap(find.text('Novo projeto'));
      await tester.pumpAndSettle();

      expect(opened, 0);
      expect(find.text('Você está gravando. Termine antes.'), findsOneWidget);
    });
  }

  testWidgets('with no session «Novo projeto» opens the new project', (
    tester,
  ) async {
    var opened = 0;
    await _openSheet(tester, canCreate: true, onNewProject: () => opened++);
    await tester.tap(find.text('Novo projeto'));
    await tester.pumpAndSettle();

    expect(opened, 1);
  });

  for (final (who, canCreate) in [
    ('whoever can create', true),
    ('a member', false),
  ]) {
    testWidgets('«Novo projeto» is ${canCreate ? '' : 'not '}offered to $who', (
      tester,
    ) async {
      await _openSheet(tester, canCreate: canCreate);
      expect(
        find.text('Novo projeto'),
        canCreate ? findsOneWidget : findsNothing,
      );
    });
  }

  for (final (list, held, shows) in [
    ('on its way', const ProjectState(isLoading: true), true),
    ('not answered yet', const ProjectState(cacheRead: true), true),
    (
      'failed',
      ProjectState(error: Exception('offline'), cacheRead: true),
      false,
    ),
  ]) {
    testWidgets(
      'nothing held, the list $list: still rows ${shows ? 'show' : 'gone'}',
      (tester) async {
        await _openSheet(tester, held: held);
        expect(find.byType(StillRows), shows ? findsOneWidget : findsNothing);
      },
    );
  }

  for (final (who, canCreate, words) in [
    ('may not create', false, 'Peça a quem cuida do projeto para te convidar.'),
    ('may create', true, 'Crie um projeto ou peça um convite.'),
  ]) {
    testWidgets('in no project, a person who $who is told how to get in', (
      tester,
    ) async {
      await _openSheet(
        tester,
        held: ProjectState(cacheRead: true, lastFetched: DateTime(2026)),
        canCreate: canCreate,
      );

      expect(find.text('Você ainda não está em um projeto'), findsOneWidget);
      expect(find.text(words), findsOneWidget);
      expect(
        find.text('Novo projeto'),
        canCreate ? findsOneWidget : findsNothing,
      );
    });
  }

  for (final (how, server, online) in [
    ('the fetch fails', _Server(const [_p1])..down = true, true),
    ('the device is offline', _Server(const [_p1]), false),
  ]) {
    testWidgets('nothing held and $how: Home\'s not-loaded line, not "no '
        'project"', (tester) async {
      await _openSheet(
        tester,
        server: server,
        online: online,
        offline: !online,
      );

      expect(find.text('Não deu para carregar o projeto.'), findsOneWidget);
      expect(find.text('Você ainda não está em um projeto'), findsNothing);
      expect(find.byType(StillRows), findsNothing);
    });
  }

  testWidgets('nothing held and the fetch pending: no words, still rows', (
    tester,
  ) async {
    final server = _Server(const [_p1])..hold = Completer<void>();
    await _openSheet(
      tester,
      server: server,
      online: true,
      settle: false,
      warm: true,
    );

    expect(find.byType(StillRows), findsOneWidget);
    expect(find.text('Você ainda não está em um projeto'), findsNothing);
  });

  testWidgets('online, a project the server gained shows while open', (
    tester,
  ) async {
    await _openSheet(
      tester,
      server: _Server(const [_p1, _p2]),
      onDevice: const [_p1],
      online: true,
    );

    expect(find.text('Guarani'), findsOneWidget);
  });

  testWidgets('online, a person added to a first project sees it', (
    tester,
  ) async {
    await _openSheet(tester, server: _Server(const [_p2]), online: true);

    expect(find.text('Guarani'), findsOneWidget);
    expect(find.text('Você ainda não está em um projeto'), findsNothing);
  });

  testWidgets('offline, the sheet shows what the device holds', (tester) async {
    await _openSheet(
      tester,
      server: _Server(const [_p1, _p2]),
      onDevice: const [_p1],
    );

    expect(find.text('Kaingang · Rute'), findsOneWidget);
    expect(find.text('Guarani'), findsNothing);
  });

  testWidgets('online but the fetch fails: the sheet shows what the device '
      'holds', (tester) async {
    await _openSheet(
      tester,
      server: _Server(const [_p1, _p2])..down = true,
      onDevice: const [_p1],
      online: true,
    );

    expect(find.text('Kaingang · Rute'), findsOneWidget);
    expect(find.text('Guarani'), findsNothing);
  });

  testWidgets('«Ver o projeto» and a rule come above the three projects, '
      'then «Novo projeto»', (tester) async {
    await _openSheet(
      tester,
      held: const ProjectState(projects: [_p1, _p2, _p3], activeProject: _p2),
      canCreate: true,
    );

    final door = tester.getRect(
      find.bySemanticsLabel(RegExp('^Ver o projeto')),
    );
    final rows = [
      for (final name in ['Kaingang · Rute', 'Guarani', 'Xokleng'])
        tester.getRect(find.text(name)),
    ];
    final newProject = tester.getRect(find.text('Novo projeto'));
    final rules = [
      for (var i = 0; i < find.byType(AppRule).evaluate().length; i++)
        tester.getRect(find.byType(AppRule).at(i)),
    ];

    expect(door.bottom, lessThanOrEqualTo(rows[0].top));
    expect(
      rules.where((r) => r.top >= door.bottom && r.bottom <= rows[0].top),
      hasLength(1),
    );
    expect(rows[0].bottom, lessThan(rows[1].top));
    expect(rows[1].bottom, lessThan(rows[2].top));
    expect(rows[2].bottom, lessThan(newProject.top));
  });

  testWidgets('with no active project the first row is the first project', (
    tester,
  ) async {
    await _openSheet(
      tester,
      held: const ProjectState(projects: [_p1, _p2, _p3]),
    );

    expect(find.bySemanticsLabel(RegExp('^Ver o projeto')), findsNothing);
    final first = tester.getRect(find.text('Kaingang · Rute')).top;
    expect(
      find
          .byType(AppRule)
          .evaluate()
          .indexed
          .where(
            (rule) =>
                tester.getRect(find.byType(AppRule).at(rule.$1)).top < first,
          ),
      isEmpty,
    );
  });

  testWidgets('«Ver o projeto» closes the sheet and opens the active page', (
    tester,
  ) async {
    await _openSheet(
      tester,
      held: const ProjectState(projects: [_p1, _p2], activeProject: _p2),
    );
    await tester.tap(find.bySemanticsLabel(RegExp('^Ver o projeto')));
    await tester.pumpAndSettle();

    expect(find.text('Trocar projeto'), findsNothing);
    expect(find.text('page p2'), findsOneWidget);
  });

  testWidgets('the close disc is 44', (tester) async {
    await _openSheet(tester);

    final disc = find.descendant(
      of: find.byType(RoundButton),
      matching: find.byType(AppDisc),
    );
    expect(tester.getSize(disc), const Size(44, 44));
  });

  for (final (who, status, body, offered) in [
    ('a manager', 200, '{"project_roles": {"p1": "manager"}}', true),
    ('a member', 200, '{"project_roles": {"p1": "member"}}', false),
    ('a user whose roles fetch fails', 500, '{}', false),
  ]) {
    testWidgets(
      '$who cold on Home: «Novo projeto» is ${offered ? '' : 'not '}offered',
      (tester) async {
        final client = _Client();
        when(
          () => client.get(any()),
        ).thenAnswer((_) async => http.Response(body, status));
        await _openSheet(
          tester,
          roles: [
            authenticatedClientProvider.overrideWithValue(client),
            authNotifierProvider.overrideWith(_Manager.new),
          ],
        );

        expect(
          find.text('Novo projeto'),
          offered ? findsOneWidget : findsNothing,
        );
      },
    );
  }
}
