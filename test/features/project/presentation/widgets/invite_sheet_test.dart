import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/widgets/invite_sheet.dart';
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
const _hint = 'Escreva pelo menos 2 letras.';

void main() {
  late _MockSearch search;
  late _MockRepo repo;
  late List<bool?> closed;

  setUp(() {
    search = _MockSearch();
    repo = _MockRepo();
    closed = [];
  });

  Future<void> openSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userSearchRepositoryProvider.overrideWithValue(search),
          projectRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    closed.add(await showInviteSheet(context, projectId: 'p1')),
                child: const Text('open'),
              ),
            ),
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

  Future<void> chooseAna(WidgetTester tester) async {
    when(() => search.search('ana')).thenAnswer((_) async => [_ana]);
    await openSheet(tester);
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

  testWidgets('the close disc closes it', (tester) async {
    await openSheet(tester);

    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();

    expect(find.text('Nome ou e-mail'), findsNothing);
  });
}
