import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/home/presentation/widgets/project_switcher_sheet.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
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
}) async {
  SharedPreferences.setMockInitialValues({});
  await pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    overrides: [
      projectNotifierProvider.overrideWith(() => _Held(held)),
      recordingSessionNotifierProvider.overrideWith(
        () => _Recording(recording),
      ),
      ...roles ?? [canCreateProjectProvider.overrideWithValue(canCreate)],
    ],
    child: Router.withConfig(
      config: GoRouter(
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
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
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
      expect(find.text('Voltar'), findsOneWidget);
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
    ('failed', ProjectState(error: Exception('offline')), false),
  ]) {
    testWidgets(
      'nothing held, the list $list: still rows ${shows ? 'show' : 'gone'}',
      (tester) async {
        await _openSheet(tester, held: held);
        expect(find.byType(StillRows), shows ? findsOneWidget : findsNothing);
      },
    );
  }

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
