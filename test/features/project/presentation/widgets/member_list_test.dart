import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project_member.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_notifier.dart';
import 'package:oral_collector/features/project/presentation/widgets/member_list.dart';
import 'package:oral_collector/features/project/presentation/widgets/member_tile.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';

import '../../../../support/notice_fill.dart';
import '../../../../support/signed_in.dart';

class _Repo extends Mock implements ProjectRepository {}

class _Reporter extends Mock implements ErrorReporter {}

class _Sync extends SyncNotifier {
  _Sync(this._online);

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online, connectivityKnown: true);
}

ProjectMember _member(
  String userId,
  String email, [
  String? name,
  String role = 'member',
]) => ProjectMember(
  id: 'access-$userId',
  projectId: 'p1',
  userId: userId,
  email: email,
  displayName: name,
  role: role,
);

class _Admin extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(
      id: 'marta',
      email: 'marta@exemplo.org',
      isPlatformAdmin: true,
    ),
  );
}

final _mixed = [
  _marta,
  _member('mem', 'mem@x.org', 'Membro', 'member'),
  _member('fac', 'fac@x.org', 'Facilitador', 'facilitator'),
  _member('men', 'men@x.org', 'Mentor', 'mentor'),
  _member('ger', 'ger@x.org', 'Gerente', 'manager'),
  _member('out', 'out@x.org', 'Outro', 'observer'),
];

Finder _takeOut(String name) => find.bySemanticsLabel('Tirar $name da equipe');

final _marta = _member('marta', 'marta@exemplo.org', 'Marta Souza');
final _paulo = _member('paulo', 'paulo@exemplo.org', 'Paulo Kaingang');
final _joana = _member('joana', 'joana.silva@exemplo.org');

late _Repo _repo;

Future<void> _pump(
  WidgetTester tester, {
  required bool canManage,
  List<ProjectMember>? members,
  bool admin = false,
  VoidCallback? onInvite,
  String fetched = 'p1',
  bool online = true,
  bool unreadable = false,
}) async {
  when(() => _repo.listMembers(fetched)).thenAnswer(
    (_) async => unreadable
        ? throw const ServerException(statusCode: 500)
        : members ?? [_marta, _paulo, _joana],
  );
  final container = ProviderContainer(
    overrides: [
      projectRepositoryProvider.overrideWithValue(_repo),
      errorReporterProvider.overrideWithValue(_Reporter()),
      syncNotifierProvider.overrideWith(() => _Sync(online)),
      admin
          ? authNotifierProvider.overrideWith(_Admin.new)
          : signedInAs('marta'),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MemberList(
            projectId: 'p1',
            canManage: canManage,
            onInvite: onInvite ?? () {},
          ),
        ),
      ),
    ),
  );
  await container.read(memberNotifierProvider.notifier).fetchMembers(fetched);
  await tester.pumpAndSettle();
}

Finder _rowAction(String name) => find.descendant(
  of: find.widgetWithText(MemberTile, name),
  matching: find.text('Tirar'),
);

Future<void> _ask(WidgetTester tester, String name) async {
  await tester.tap(_rowAction(name));
  await tester.pumpAndSettle();
}

Future<void> _answer(WidgetTester tester, String word) async {
  await tester.tap(find.widgetWithText(AppButton, word));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

Future<void> _removal() => _repo.removeMember('p1', 'paulo');

void main() {
  setUp(() => _repo = _Repo());

  testWidgets('a team that cannot be read says so and is asked again', (
    tester,
  ) async {
    await _pump(tester, canManage: true, unreadable: true);
    when(
      () => _repo.inviteMember(projectId: 'p1', email: 'a@b.c', role: 'member'),
    ).thenThrow(const ServerException(statusCode: 500));
    await ProviderScope.containerOf(tester.element(find.byType(MemberList)))
        .read(memberNotifierProvider.notifier)
        .inviteMember(projectId: 'p1', email: 'a@b.c', role: 'member');
    await tester.pumpAndSettle();

    expect(find.text('Não deu para carregar a equipe.'), findsOneWidget);
    expect(find.byType(StillRows), findsNothing);
    expect(find.text('Ainda não há ninguém na equipe.'), findsNothing);

    when(() => _repo.listMembers('p1')).thenAnswer((_) async => [_paulo]);
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('Paulo Kaingang'), findsOneWidget);
    expect(find.text('Não deu para carregar a equipe.'), findsNothing);
  });

  testWidgets('with no internet and no team held it says it will come', (
    tester,
  ) async {
    await _pump(tester, canManage: false, online: false);

    expect(
      find.text('Sem internet. A equipe aparece quando você conectar.'),
      findsOneWidget,
    );
    expect(find.text('Tentar de novo'), findsNothing);
    expect(find.byType(StillRows), findsNothing);
    expect(find.text('Ainda não há ninguém na equipe.'), findsNothing);
  });

  testWidgets("another project's team never shows, still rows do", (
    tester,
  ) async {
    await _pump(tester, canManage: false, fetched: 'p2');

    expect(find.byType(StillRows), findsOneWidget);
    expect(find.text('Paulo Kaingang'), findsNothing);
    expect(find.byType(MemberTile), findsNothing);
  });

  testWidgets('whoever cares for the project takes out anyone but themselves', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, canManage: true);

    expect(find.text('Marta Souza (você)'), findsOneWidget);
    expect(find.text('Tirar'), findsNWidgets(2));
    expect(
      find.bySemanticsLabel('Tirar Paulo Kaingang da equipe'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Tirar joana.silva@exemplo.org da equipe'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Tirar Marta Souza da equipe'), findsNothing);
    expect(find.text('Convidar'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a member sees the same people with no way to change the team', (
    tester,
  ) async {
    await _pump(tester, canManage: false);

    expect(find.text('Paulo Kaingang'), findsOneWidget);
    expect(find.text('paulo@exemplo.org'), findsOneWidget);
    expect(find.text('Marta Souza (você)'), findsOneWidget);
    expect(find.text('Tirar'), findsNothing);
    expect(find.text('Convidar'), findsNothing);
  });

  testWidgets('a person with no name is their e-mail, and its first letter', (
    tester,
  ) async {
    await _pump(tester, canManage: false);

    expect(find.text('joana.silva@exemplo.org'), findsOneWidget);
    expect(find.text('J'), findsOneWidget);
    expect(find.text('PK'), findsOneWidget);
  });

  testWidgets('a blank name counts as no name', (tester) async {
    await _pump(
      tester,
      canManage: false,
      members: [_marta, _member('rui', 'rui@exemplo.org', '  ')],
    );

    expect(find.text('rui@exemplo.org'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
  });

  testWidgets('with nobody but the viewer the card says the team is empty', (
    tester,
  ) async {
    await _pump(tester, canManage: true, members: [_marta]);

    expect(find.text('Ainda não há ninguém na equipe.'), findsOneWidget);
    expect(find.text('Marta Souza (você)'), findsNothing);
    expect(find.text('Convidar'), findsOneWidget);
  });

  testWidgets('«Tirar» asks first, and a yes takes the person out once', (
    tester,
  ) async {
    when(_removal).thenAnswer((_) async {});
    await _pump(tester, canManage: true);

    await _ask(tester, 'Paulo Kaingang');
    await _answer(tester, 'Cancelar');

    verifyNever(_removal);
    await _ask(tester, 'Paulo Kaingang');
    expect(find.text('Tirar da equipe?'), findsOneWidget);
    expect(find.text('Paulo Kaingang deixa de ver o projeto.'), findsOneWidget);
    verifyNever(_removal);

    await _answer(tester, 'Tirar');

    verify(_removal).called(1);
    expect(find.text('Paulo Kaingang'), findsNothing);
    expect(find.text('Paulo Kaingang saiu da equipe'), findsOneWidget);
  });

  testWidgets('the row leaves at once and comes back whole when refused', (
    tester,
  ) async {
    final server = Completer<void>();
    when(_removal).thenAnswer((_) => server.future);
    await _pump(tester, canManage: true);

    await _ask(tester, 'Paulo Kaingang');
    await _answer(tester, 'Tirar');

    expect(_rowAction('Paulo Kaingang').hitTestable(), findsNothing);

    server.completeError(Exception('refused'));
    await tester.pumpAndSettle();

    expect(_rowAction('Paulo Kaingang').hitTestable(), findsOneWidget);
    const refused = 'Não deu para tirar. Tente de novo.';
    expect(noticeFill(tester, refused), AppColors.light.error);
  });

  testWidgets('taking out the only other person leaves the empty card', (
    tester,
  ) async {
    when(_removal).thenAnswer((_) async {});
    await _pump(tester, canManage: true, members: [_marta, _paulo]);

    await _ask(tester, 'Paulo Kaingang');
    await _answer(tester, 'Tirar');

    expect(find.text('Ainda não há ninguém na equipe.'), findsOneWidget);
  });

  testWidgets('a manager takes out only whom the server lets them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, canManage: true, members: _mixed);

    expect(find.text('Tirar'), findsNWidgets(3));
    for (final name in ['Membro', 'Facilitador', 'Mentor']) {
      expect(_takeOut(name), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('a platform admin takes out anyone but themselves', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, canManage: true, members: _mixed, admin: true);

    expect(find.text('Tirar'), findsNWidgets(5));
    expect(_takeOut('Marta Souza'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a member alone in the team reads that it is empty', (
    tester,
  ) async {
    await _pump(tester, canManage: false, members: [_marta]);

    expect(find.text('Ainda não há ninguém na equipe.'), findsOneWidget);
    expect(find.text('Marta Souza (você)'), findsNothing);
    expect(find.text('Convidar'), findsNothing);
  });

  testWidgets('«Convidar» opens the invitation', (tester) async {
    var invited = 0;
    await _pump(tester, canManage: true, onInvite: () => invited++);

    await tester.tap(find.text('Convidar'));

    expect(invited, 1);
  });
}
