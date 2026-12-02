import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/project/domain/entities/project_member.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_state.dart';
import 'package:oral_collector/features/project/presentation/widgets/project_member_picker_sheet.dart';

import '../../../../support/text_scale.dart';

const _marta = ProjectMember(
  id: 'm1',
  projectId: 'p',
  userId: 'u1',
  email: 'marta@exemplo.org',
  displayName: 'Marta',
);
const _joao = ProjectMember(
  id: 'm2',
  projectId: 'p',
  userId: 'u2',
  email: 'joao@exemplo.org',
  displayName: 'João',
);
const _nameless = ProjectMember(
  id: 'm3',
  projectId: 'p',
  userId: 'u3',
  email: 'sem.nome@exemplo.org',
);

class _Members extends MemberNotifier {
  @override
  MemberState build() => const MemberState(members: [_marta, _joao, _nameless]);
}

class _SignedIn extends AuthNotifier {
  _SignedIn(this._user);

  final User _user;

  @override
  AuthState build() => AuthState(currentUser: _user);
}

Future<void> _open(WidgetTester tester, {required User me}) async {
  await pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    overrides: [
      memberNotifierProvider.overrideWith(_Members.new),
      authNotifierProvider.overrideWith(() => _SignedIn(me)),
    ],
    child: Builder(
      builder: (context) => TextButton(
        onPressed: () => showProjectMemberPickerSheet(context, projectId: 'p'),
        child: const Text('open'),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

const _martaAccount = User(
  id: 'u1',
  email: 'marta@exemplo.org',
  displayName: 'Marta',
  isPlatformAdmin: false,
);
const _namelessAccount = User(
  id: 'u3',
  email: 'sem.nome@exemplo.org',
  isPlatformAdmin: false,
);

void main() {
  testWidgets('the person with a name reads «Você · e-mail» under the name', (
    tester,
  ) async {
    await _open(tester, me: _martaAccount);

    expect(find.text('Você · marta@exemplo.org'), findsOneWidget);
    expect(find.text('joao@exemplo.org'), findsOneWidget);
  });

  testWidgets(
    'the person with no name reads «Você · e-mail» as the only line',
    (tester) async {
      await _open(tester, me: _namelessAccount);

      expect(find.text('Você · sem.nome@exemplo.org'), findsOneWidget);
      expect(find.text('sem.nome@exemplo.org'), findsNothing);
    },
  );

  testWidgets('a member with no name who is not the person shows the e-mail', (
    tester,
  ) async {
    await _open(tester, me: _martaAccount);

    expect(find.text('sem.nome@exemplo.org'), findsOneWidget);
  });

  testWidgets('typing narrows by name and by e-mail, «Qualquer pessoa» stays', (
    tester,
  ) async {
    await _open(tester, me: _martaAccount);

    await tester.enterText(find.byType(TextField), 'joão');
    await tester.pumpAndSettle();
    expect(find.text('João'), findsOneWidget);
    expect(find.text('Marta'), findsNothing);
    expect(find.text('Qualquer pessoa'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sem.nome@');
    await tester.pumpAndSettle();
    expect(find.text('sem.nome@exemplo.org'), findsOneWidget);
    expect(find.text('João'), findsNothing);
    expect(find.text('Qualquer pessoa'), findsOneWidget);
  });

  testWidgets('«Qualquer pessoa» answers with the select-all member', (
    tester,
  ) async {
    ProjectMember? answer;
    await pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      overrides: [
        memberNotifierProvider.overrideWith(_Members.new),
        authNotifierProvider.overrideWith(() => _SignedIn(_martaAccount)),
      ],
      child: Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await showProjectMemberPickerSheet(
            context,
            projectId: 'p',
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Qualquer pessoa'));
    await tester.pumpAndSettle();

    expect(answer, selectAllMember);
  });
}
