import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_state.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/project/presentation/project_settings_screen.dart';
import 'package:oral_collector/features/project/presentation/widgets/invite_sheet.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/features/user/data/user_lookup_provider.dart';
import 'package:oral_collector/features/user/data/user_search_repository.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';

import '../../../../support/notice_fill.dart';

class _MockSearch extends Mock implements UserSearchRepository {}

class _MockRepo extends Mock implements ProjectRepository {}

const _ana = UserLookup(
  id: 'u1',
  email: 'ana@exemplo.org',
  displayName: 'Ana Lima',
);
const _project = Project(id: 'p1', name: 'Kwanga', languageId: 'l1');
const _nobody = 'Ninguém com esse nome tem conta no app.';
const _onlyAccounts =
    'Só aparece quem já tem conta no app. Escreva pelo menos 2 letras.';
const _hint = 'Escreva pelo menos 2 letras.';

class _Projects extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(projects: [_project]);
}

class _Manager extends RoleNotifier {
  @override
  RoleState build() => const RoleState();

  @override
  bool canManageProject(String projectId) => true;

  @override
  Future<void> fetchRoleForProject(String projectId) async {}
}

final _asked = <String>[];

class _Members extends MemberNotifier {
  @override
  MemberState build() => const MemberState();

  @override
  Future<void> fetchMembers(String projectId) async => _asked.add(projectId);
}

class _Online extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
}

void main() {
  late _MockSearch search;
  late _MockRepo repo;
  late List<bool?> closed;

  setUp(() {
    search = _MockSearch();
    repo = _MockRepo();
    closed = [];
  });

  Future<void> pumpHome(
    WidgetTester tester,
    Widget home, {
    double width = 390,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userSearchRepositoryProvider.overrideWithValue(search),
          projectRepositoryProvider.overrideWithValue(repo),
          ...overrides,
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester, {double width = 390}) async {
    await pumpHome(
      tester,
      width: width,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                closed.add(await showInviteSheet(context, projectId: 'p1')),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextFormField), text);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  bool sendIsOff(WidgetTester tester) =>
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Enviar convite'),
          )
          .onPressed ==
      null;

  Future<void> invite() => repo.inviteMember(
    projectId: any(named: 'projectId'),
    email: any(named: 'email'),
    role: any(named: 'role'),
  );

  Future<void> chooseAna(WidgetTester tester, {double width = 390}) async {
    when(() => search.search('ana')).thenAnswer((_) async => [_ana]);
    await openSheet(tester, width: width);
    await type(tester, 'ana');
    await tester.tap(find.text('Ana Lima'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  int? role(WidgetTester tester) =>
      tester.widget<AppSelector>(find.byType(AppSelector)).selectedIndex;

  testWidgets('a person leads to who joins and as what', (tester) async {
    await chooseAna(tester);

    for (final text in [
      'Quem',
      'Ana Lima',
      'ana@exemplo.org',
      'Trocar',
      'Entra como',
      'Gestor',
      'O gestor também convida, tira da equipe e edita o projeto.',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.byType(TextFormField), findsNothing);
    expect(role(tester), 0);
    expect(sendIsOff(tester), isFalse);
  });

  for (final (word, sent) in [(null, 'member'), ('Gestor', 'manager')]) {
    testWidgets('the invitation goes once as $sent and the sheet closes', (
      tester,
    ) async {
      when(invite).thenAnswer((_) async {});
      await chooseAna(tester);

      if (word != null) await tap(tester, word);
      await tap(tester, 'Enviar convite');

      verify(
        () => repo.inviteMember(
          projectId: 'p1',
          email: 'ana@exemplo.org',
          role: sent,
        ),
      ).called(1);
      expect(closed, [true]);
      expect(find.text('Quem'), findsNothing);
    });
  }

  testWidgets('a refused invitation keeps the person and the role', (
    tester,
  ) async {
    when(invite).thenAnswer(
      (_) async => throw const ConflictException(cause: 'already a member'),
    );
    await chooseAna(tester);

    await tap(tester, 'Gestor');
    await tap(tester, 'Enviar convite');

    expect(
      noticeFill(tester, 'Não deu para convidar. Tente de novo.'),
      AppColors.light.error,
    );
    expect(find.textContaining('already a member'), findsNothing);
    expect(find.text('Ana Lima'), findsOneWidget);
    expect(role(tester), 1);
    expect(sendIsOff(tester), isFalse);
    expect(closed, isEmpty);
  });

  testWidgets('while it sends, nothing can be changed, closed or sent twice', (
    tester,
  ) async {
    final answer = Completer<void>();
    when(invite).thenAnswer((_) => answer.future);
    await chooseAna(tester);

    await tester.tap(find.text('Enviar convite'));
    await tester.pump();

    expect(sendIsOff(tester), isTrue);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(find.text('Gestor'));
    await tester.tap(find.text('Trocar'));
    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Quem'), findsOneWidget);
    expect(role(tester), 0);
    answer.complete();
    await tester.pumpAndSettle();
    expect(closed, [true]);
  });

  testWidgets('«Trocar» goes back to an empty search', (tester) async {
    await chooseAna(tester);
    await tap(tester, 'Gestor');

    await tap(tester, 'Trocar');

    expect(find.text('Nome ou e-mail'), findsOneWidget);
    expect(find.text(_hint), findsOneWidget);
    expect(find.text('ana'), findsNothing);
    expect(find.text('Ana Lima'), findsNothing);
    expect(sendIsOff(tester), isTrue);

    const bruno = UserLookup(id: 'u2', email: 'bruno@exemplo.org');
    when(() => search.search('bru')).thenAnswer((_) async => [bruno]);
    await type(tester, 'bru');
    await tap(tester, 'bruno@exemplo.org');

    expect(role(tester), 0);
  });

  testWidgets('it opens asking for 2 letters, with the send off', (
    tester,
  ) async {
    await openSheet(tester);

    expect(find.text('Convidar'), findsOneWidget);
    expect(find.text('Nome ou e-mail'), findsOneWidget);
    expect(find.text(_hint), findsOneWidget);
    expect(sendIsOff(tester), isTrue);

    await type(tester, ' a ');

    expect(find.text(_hint), findsOneWidget);
    verifyNever(() => search.search(any()));
  });

  testWidgets('2 letters list the people found, by name and e-mail', (
    tester,
  ) async {
    when(() => search.search('an')).thenAnswer((_) async => [_ana]);
    await openSheet(tester);

    await type(tester, ' an ');

    expect(find.text('Ana Lima'), findsOneWidget);
    expect(find.text('ana@exemplo.org'), findsOneWidget);
    expect(find.text('AL'), findsOneWidget);
    expect(find.text(_hint), findsNothing);
  });

  testWidgets('nobody found says so, until a new search is answered', (
    tester,
  ) async {
    final answer = Completer<List<UserLookup>>();
    when(() => search.search('zé')).thenAnswer((_) async => []);
    when(() => search.search('zéa')).thenAnswer((_) => answer.future);
    await openSheet(tester);

    await type(tester, 'zé');
    expect(find.text(_nobody), findsOneWidget);

    await type(tester, 'zéa');
    expect(find.text(_nobody), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    answer.complete([_ana]);
    await tester.pumpAndSettle();
    expect(find.text('Ana Lima'), findsOneWidget);
  });

  testWidgets('a search that fails reads as nobody found', (tester) async {
    when(() => search.search('an')).thenAnswer((_) async => [_ana]);
    when(
      () => search.search('ana'),
    ).thenAnswer((_) async => throw Exception('offline'));
    await openSheet(tester);

    await type(tester, 'an');
    await type(tester, 'ana');

    expect(find.text(_nobody), findsOneWidget);
    expect(find.text('Ana Lima'), findsNothing);
  });

  testWidgets('an answer that arrives after the text changed is dropped', (
    tester,
  ) async {
    final late = Completer<List<UserLookup>>();
    when(() => search.search('an')).thenAnswer((_) => late.future);
    await openSheet(tester);

    await type(tester, 'an');
    await type(tester, '');
    late.complete([_ana]);
    await tester.pumpAndSettle();

    expect(find.text('Ana Lima'), findsNothing);
    expect(find.text(_hint), findsOneWidget);
  });

  testWidgets('the close disc and the ground close it, sending nothing', (
    tester,
  ) async {
    await chooseAna(tester);
    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Quem'), findsNothing);

    await tap(tester, 'open');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Nome ou e-mail'), findsNothing);
    verifyNever(invite);
  });

  testWidgets('the wide window explains who appears and offers «Cancelar»', (
    tester,
  ) async {
    await chooseAna(tester, width: 1280);

    expect(find.text('Cancelar'), findsOneWidget);
    await tap(tester, 'Trocar');
    expect(find.text(_onlyAccounts), findsOneWidget);
    expect(find.text(_hint), findsNothing);
    expect(find.text('Enviar convite'), findsNothing);

    await type(tester, 'ana');
    expect(find.text(_onlyAccounts), findsOneWidget);
    await tap(tester, 'Ana Lima');
    await tap(tester, 'Cancelar');

    expect(find.text('Quem'), findsNothing);
    verifyNever(invite);
  });

  testWidgets(
    'from the project, a sent invitation is said and the team asked',
    (tester) async {
      when(invite).thenAnswer((_) async {});
      when(() => repo.getProject('p1')).thenAnswer((_) async => _project);
      when(
        () => repo.getProjectStats('p1'),
      ).thenAnswer((_) async => const ProjectStats());
      when(() => search.search('ana')).thenAnswer((_) async => [_ana]);
      await pumpHome(
        tester,
        const ProjectSettingsScreen(projectId: 'p1'),
        overrides: [
          syncNotifierProvider.overrideWith(_Online.new),
          projectNotifierProvider.overrideWith(_Projects.new),
          roleNotifierProvider.overrideWith(_Manager.new),
          memberNotifierProvider.overrideWith(_Members.new),
        ],
      );
      await tester.scrollUntilVisible(find.text('Convidar'), 200);
      await tap(tester, 'Convidar');
      await type(tester, 'ana');
      await tap(tester, 'Ana Lima');
      _asked.clear();

      await tester.tap(find.text('Enviar convite'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Convite enviado'), findsOneWidget);
      expect(find.text('Quem'), findsNothing);
      expect(_asked, ['p1']);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    },
  );
}
