import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/project/data/project_cache.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/create_project_dialog.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/error_helpers.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/notice_fill.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _EmptyCache implements ProjectCache {
  @override
  Future<ProjectCacheSnapshot?> read() async => null;

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {}
}

class _OfflineSync extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
}

final _l10n = AppLocalizationsEn();
const _terena = Language(id: 'ter', name: 'Terena', code: 'ter');
const _created = Project(id: 'new', name: 'Terena · Atos', languageId: 'ter');

void main() {
  late _MockProjectRepository repo;
  late ProviderContainer container;
  late List<bool?> closed;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = _MockProjectRepository();
    closed = [];
  });

  Future<void> openSheet(WidgetTester tester) async {
    container = ProviderContainer(
      overrides: [
        projectRepositoryProvider.overrideWithValue(repo),
        projectCacheProvider.overrideWithValue(_EmptyCache()),
        syncNotifierProvider.overrideWith(_OfflineSync.new),
      ],
    );
    addTearDown(container.dispose);
    container.read(projectNotifierProvider.notifier).setLanguages([_terena]);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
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
                    closed.add(await showCreateProjectSheet(context)),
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

  Future<void> fill(WidgetTester tester, {bool chooseLanguage = true}) async {
    await tester.enterText(find.byType(TextFormField).first, 'Terena · Atos');
    if (chooseLanguage) {
      await tester.tap(find.text(_l10n.project_selectLanguage));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terena'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('creates the project, closes, activates it and says so', (
    tester,
  ) async {
    when(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
      ),
    ).thenAnswer((_) async => _created);
    await openSheet(tester);
    await fill(tester);

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();

    verify(
      () => repo.createProject(
        name: 'Terena · Atos',
        languageId: 'ter',
        description: null,
      ),
    ).called(1);
    final state = container.read(projectNotifierProvider);
    expect(closed, [true]);
    expect(find.text(_l10n.project_createProject), findsNothing);
    expect(state.projects, [_created]);
    expect(state.activeProject, _created);
    expect(noticeFill(tester, _l10n.project_created), AppColors.light.primary);
  });

  testWidgets('no language: nothing is created and the notice fails', (
    tester,
  ) async {
    await openSheet(tester);
    await fill(tester, chooseLanguage: false);

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pump();
    await tester.pump();

    verifyNever(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
      ),
    );
    expect(closed, isEmpty);
    expect(find.text(_l10n.project_createProject), findsOneWidget);
    expect(
      noticeFill(tester, _l10n.project_languageRequired),
      AppColors.light.error,
    );
  });

  testWidgets('the server refuses: the sheet keeps what was typed', (
    tester,
  ) async {
    const refusal = ServerException(statusCode: 500);
    when(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
      ),
    ).thenThrow(refusal);
    await openSheet(tester);
    await fill(tester);
    await tester.enterText(find.byType(TextFormField).last, 'Acts in Terena');

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pump();
    await tester.pump();

    expect(closed, isEmpty);
    expect(find.text('Terena · Atos'), findsOneWidget);
    expect(find.text('Terena'), findsOneWidget);
    expect(find.text('Acts in Terena'), findsOneWidget);
    expect(
      noticeFill(tester, friendlyErrorFor(refusal, _l10n)),
      AppColors.light.error,
    );
  });

  testWidgets('while it creates the sheet cannot be left', (tester) async {
    final held = Completer<Project>();
    when(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
      ),
    ).thenAnswer((_) => held.future);
    await openSheet(tester);
    await fill(tester);

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pump();

    expect(
      tester.widget<RoundButton>(find.byType(RoundButton)).onPressed,
      null,
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(await navigator.maybePop(), isTrue);
    await tester.pump();
    expect(find.text(_l10n.project_createProject), findsOneWidget);

    held.complete(_created);
    await tester.pumpAndSettle();

    expect(closed, [true]);
    expect(find.text(_l10n.project_created), findsOneWidget);
  });

  Future<void> openLanguages(WidgetTester tester) async {
    await tester.tap(find.text(_l10n.project_selectLanguage));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextFormField).last, text);
    await tester.pumpAndSettle();
  }

  for (final scale in [1.0, 1.3]) {
    testWidgets('no match on a small phone with the keyboard up, text $scale: '
        'the add button stays above the keyboard', (tester) async {
      await openSheet(tester);
      tester.view.physicalSize = const Size(375, 667) * 3;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openLanguages(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260 * 3);
      addTearDown(tester.view.resetViewInsets);
      await search(tester, 'zzz');

      final button = find.text(_l10n.project_addAsNewLanguage('zzz'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getBottomLeft(button).dy, lessThanOrEqualTo(667 - 260));
    });
  }

  testWidgets('the languages arriving after the sheet opened replace the '
      'still rows', (tester) async {
    await openSheet(tester);
    container.read(projectNotifierProvider.notifier).setLanguages([]);
    await openLanguages(tester);

    container.read(projectNotifierProvider.notifier).setLanguages([_terena]);
    await tester.pumpAndSettle();

    expect(find.byType(StillRows), findsNothing);
    expect(find.text('Terena'), findsWidgets);
    await search(tester, 'zzz');
    expect(find.text(_l10n.project_addAsNewLanguage('zzz')), findsOneWidget);
  });

  testWidgets('stray spaces in the search do not hide a language or offer a '
      'blank one', (tester) async {
    await openSheet(tester);
    await openLanguages(tester);

    await search(tester, 'Terena ');
    expect(find.text(_l10n.project_addAsNewLanguage('Terena')), findsNothing);
    expect(find.text('ter'), findsOneWidget);

    await search(tester, '   ');
    expect(find.text(_l10n.project_addAsNewLanguage('')), findsNothing);
    expect(find.text('ter'), findsOneWidget);
  });

  testWidgets('closing the sheet while a language is created still keeps it '
      'in the languages held', (tester) async {
    final held = Completer<Language>();
    when(
      () => repo.createLanguage(
        name: any(named: 'name'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) => held.future);
    await openSheet(tester);
    await openLanguages(tester);
    await tester.tap(find.text(_l10n.project_addNewLanguage));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(fields.evaluate().length - 2), 'Kosraean');
    await tester.enterText(fields.last, 'kos');
    await tester.tap(
      find.widgetWithText(ElevatedButton, _l10n.project_addLanguage),
    );
    await tester.pump();

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    const kosraean = Language(id: 'kos', name: 'Kosraean', code: 'kos');
    held.complete(kosraean);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(container.read(projectNotifierProvider).languages, [
      _terena,
      kosraean,
    ]);
  });

  testWidgets('the search sign is 18 across, not stretched by the field', (
    tester,
  ) async {
    await openSheet(tester);
    await openLanguages(tester);

    final sign = find.byWidgetPredicate(
      (w) => w is BrushSign && w.sign == Sign.search,
    );

    expect(tester.getSize(sign), const Size.square(18));
  });
}
