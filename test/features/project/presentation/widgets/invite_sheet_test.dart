import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/project/presentation/widgets/invite_sheet.dart';
import 'package:oral_collector/features/user/data/user_lookup_provider.dart';
import 'package:oral_collector/features/user/data/user_search_repository.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

class _MockSearch extends Mock implements UserSearchRepository {}

const _ana = UserLookup(
  id: 'u1',
  email: 'ana@exemplo.org',
  displayName: 'Ana Lima',
);
const _hint = 'Escreva pelo menos 2 letras.';

void main() {
  late _MockSearch search;

  setUp(() => search = _MockSearch());

  Future<void> openSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [userSearchRepositoryProvider.overrideWithValue(search)],
        child: MaterialApp(
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showInviteSheet(context, projectId: 'p1'),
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
