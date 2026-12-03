import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project_member.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_notifier.dart';
import 'package:oral_collector/features/project/presentation/widgets/member_list.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../../support/signed_in.dart';

class _Repo extends Mock implements ProjectRepository {}

class _Online extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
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
}) async {
  when(
    () => _repo.listMembers('p1'),
  ).thenAnswer((_) async => members ?? [_marta, _paulo, _joana]);
  final container = ProviderContainer(
    overrides: [
      projectRepositoryProvider.overrideWithValue(_repo),
      syncNotifierProvider.overrideWith(_Online.new),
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
            onRemove: (_) {},
          ),
        ),
      ),
    ),
  );
  await container.read(memberNotifierProvider.notifier).fetchMembers('p1');
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => _repo = _Repo());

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
