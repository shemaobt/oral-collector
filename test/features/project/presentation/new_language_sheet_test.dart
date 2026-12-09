import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/data/repositories/project_repository_impl.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/widgets/new_language_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockStorage extends Mock implements FlutterSecureStorage {}

final _l10n = AppLocalizationsEn();
const _kosraean = Language(id: 'k1', name: 'Kosraean', code: 'kos');

void main() {
  late _MockProjectRepository repo;
  late ProviderContainer container;
  late List<Language?> closed;

  setUp(() {
    repo = _MockProjectRepository();
    closed = [];
  });

  Future<Completer<Language>> openSheet(
    WidgetTester tester, {
    String name = '',
    ProjectRepository? repository,
  }) async {
    final held = Completer<Language>();
    when(
      () => repo.createLanguage(
        name: any(named: 'name'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) => held.future);
    container = ProviderContainer(
      overrides: [
        projectRepositoryProvider.overrideWithValue(repository ?? repo),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    closed.add(await showNewLanguageSheet(context, name: name)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return held;
  }

  Finder field(int index) => find.byType(TextFormField).at(index);

  testWidgets('an empty name and code say so and nothing is sent', (
    tester,
  ) async {
    await openSheet(tester);

    await tester.tap(find.text(_l10n.project_addLanguage));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.project_languageNameRequired), findsOneWidget);
    expect(find.text(_l10n.project_languageCodeRequired), findsOneWidget);
    verifyNever(
      () => repo.createLanguage(
        name: any(named: 'name'),
        code: any(named: 'code'),
      ),
    );
  });

  testWidgets('while it adds: nothing spins, it cannot be left or sent '
      'again', (tester) async {
    final held = await openSheet(tester, name: 'Kosraean');
    await tester.enterText(field(1), 'kos');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.showKeyboard(field(1));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, null);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    verify(
      () => repo.createLanguage(
        name: any(named: 'name'),
        code: any(named: 'code'),
      ),
    ).called(1);
    final disc = tester.widget<RoundButton>(find.byType(RoundButton));
    expect(disc.onPressed, null);
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pump();
    expect(find.text(_l10n.project_addLanguageTitle), findsOneWidget);
    expect(closed, isEmpty);

    held.complete(_kosraean);
    await tester.pumpAndSettle();
    expect(closed, [_kosraean]);
    expect(container.read(projectNotifierProvider).languages, [_kosraean]);
  });

  testWidgets('no answer in 30 s: the sheet unlocks with what was typed and '
      'says so', (tester) async {
    final storage = _MockStorage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 't');
    final client = AuthenticatedClient(
      client: MockClient((_) => Completer<http.Response>().future),
      storage: storage,
    );
    await openSheet(
      tester,
      name: 'Kosraean',
      repository: ProjectRepositoryImpl(
        client: client,
        reporter: const NoopErrorReporter(),
      ),
    );
    await tester.enterText(field(1), 'kos');
    await tester.tap(find.text(_l10n.project_addLanguage));
    await tester.pump(const Duration(seconds: 30));
    await tester.pump();

    expect(find.text(_l10n.error_timeout), findsOneWidget);
    expect(find.text('Kosraean'), findsOneWidget);
    expect(find.text('kos'), findsOneWidget);
    expect(
      tester.widget<AppButton>(find.byType(AppButton)).onPressed,
      isNotNull,
    );
    expect(
      tester.widget<RoundButton>(find.byType(RoundButton)).onPressed,
      isNotNull,
    );
    expect(closed, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });
}
