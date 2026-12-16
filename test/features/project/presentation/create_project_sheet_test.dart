import 'dart:async' hide TimeoutException;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_motion.dart';
import 'package:oral_collector/features/project/data/project_cache.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_update.dart';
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
const _kosraean = Language(id: 'kos', name: 'Kosraean', code: 'kos');
const _retyped = Project(id: 'new', name: 'Kosrae · Atos', languageId: 'kos');

void main() {
  late _MockProjectRepository repo;
  late ProviderContainer container;
  late List<bool?> closed;

  setUpAll(() => registerFallbackValue(const ProjectUpdate()));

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
        clientKey: any(named: 'clientKey'),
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
        clientKey: any(named: 'clientKey'),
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
        clientKey: any(named: 'clientKey'),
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
        clientKey: any(named: 'clientKey'),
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

  List<Object?> sentKeys() => verify(
    () => repo.createProject(
      name: any(named: 'name'),
      languageId: any(named: 'languageId'),
      description: any(named: 'description'),
      clientKey: captureAny(named: 'clientKey'),
    ),
  ).captured;

  testWidgets('«Create» tapped again after an error sends the same key', (
    tester,
  ) async {
    var tries = 0;
    when(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
        clientKey: any(named: 'clientKey'),
      ),
    ).thenAnswer((_) async {
      if (++tries == 1) throw const ServerException(statusCode: 500);
      return _created;
    });
    await openSheet(tester);
    await fill(tester);

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle(const Duration(seconds: 30));
    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();

    final [first, second] = sentKeys();
    expect(first, isA<String>());
    expect(second, first);
    expect(closed, [true]);
  });

  void answerAfter(List<Exception> failures) {
    var tries = 0;
    when(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
        clientKey: any(named: 'clientKey'),
      ),
    ).thenAnswer((_) async {
      if (tries < failures.length) throw failures[tries++];
      return _created;
    });
  }

  for (final lost in [const TimeoutException(), const NetworkException()]) {
    testWidgets('no answer (${lost.runtimeType}), then the second send '
        'answers: the sheet closes on the project', (tester) async {
      answerAfter([lost]);
      await openSheet(tester);
      await fill(tester);

      await tester.tap(find.text(_l10n.project_createProject));
      await tester.pumpAndSettle();

      final [first, second] = sentKeys();
      expect(second, first);
      expect(closed, [true]);
      final state = container.read(projectNotifierProvider);
      expect(state.projects, [_created]);
      expect(state.activeProject, _created);
      expect(
        noticeFill(tester, _l10n.project_created),
        AppColors.light.primary,
      );
    });
  }

  testWidgets('both sends get no answer: the sheet keeps what was typed, and '
      '«Create» again sends the same key', (tester) async {
    answerAfter([const TimeoutException(), const TimeoutException()]);
    await openSheet(tester);
    await fill(tester);

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();

    expect(closed, isEmpty);
    expect(find.text('Terena · Atos'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 30));
    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();

    final keys = sentKeys();
    expect(keys, hasLength(3));
    expect(keys.toSet(), hasLength(1));
    expect(closed, [true]);
  });

  testWidgets('a refusal is sent once', (tester) async {
    answerAfter([const ServerException(statusCode: 500)]);
    await openSheet(tester);
    await fill(tester);

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();

    expect(sentKeys(), hasLength(1));
    expect(closed, isEmpty);
  });

  testWidgets('a project of the same name and language in the list is never '
      'adopted nor edited', (tester) async {
    const lookalike = Project(
      id: 'theirs',
      name: 'Terena · Atos',
      languageId: 'ter',
      description: 'B',
    );
    when(() => repo.listProjects()).thenAnswer((_) async => [lookalike]);
    when(() => repo.listLanguages()).thenAnswer((_) async => [_terena]);
    answerAfter([const TimeoutException(), const TimeoutException()]);
    await openSheet(tester);
    await container.read(projectNotifierProvider.notifier).fetchProjects();
    await fill(tester);

    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();

    verifyNever(() => repo.updateProject(any(), any()));
    expect(closed, isEmpty);
    expect(find.text(_l10n.project_created), findsNothing);
    expect(
      container
          .read(projectNotifierProvider)
          .projects
          .map((p) => (p.id, p.description)),
      [('theirs', 'B')],
    );
  });

  group(
    '«Create» again after no answer, with the name and language changed,',
    () {
      Future<void> createChangeAndCreateAgain(WidgetTester tester) async {
        var tries = 0;
        when(
          () => repo.createProject(
            name: any(named: 'name'),
            languageId: any(named: 'languageId'),
            description: any(named: 'description'),
            clientKey: any(named: 'clientKey'),
          ),
        ).thenAnswer((_) async {
          if (++tries <= 2) throw const TimeoutException();
          return _created;
        });
        await openSheet(tester);
        container.read(projectNotifierProvider.notifier).setLanguages([
          _terena,
          _kosraean,
        ]);
        await fill(tester);
        await tester.tap(find.text(_l10n.project_createProject));
        await tester.pumpAndSettle();
        await tester.pumpAndSettle(const Duration(seconds: 30));
        await tester.enterText(
          find.byType(TextFormField).first,
          'Kosrae · Atos',
        );
        await tester.tap(find.text('Terena'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kosraean'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(_l10n.project_createProject));
        await tester.pumpAndSettle();
      }

      testWidgets('is one project with the new name and language', (
        tester,
      ) async {
        when(
          () => repo.updateProject('new', any()),
        ).thenAnswer((_) async => _retyped);

        await createChangeAndCreateAgain(tester);

        final [update as ProjectUpdate] = verify(
          () => repo.updateProject('new', captureAny()),
        ).captured;
        expect(update.toJson(), {
          'name': 'Kosrae · Atos',
          'language_id': 'kos',
        });
        expect(container.read(projectNotifierProvider).activeProject, _retyped);
        expect(closed, [true]);
      });

      testWidgets('and the edit refused, keeps the sheet and does not say '
          'created', (tester) async {
        const refusal = ServerException(statusCode: 500);
        when(() => repo.updateProject('new', any())).thenThrow(refusal);

        await createChangeAndCreateAgain(tester);

        expect(closed, isEmpty);
        expect(find.text('Kosrae · Atos'), findsOneWidget);
        expect(find.text(_l10n.project_created), findsNothing);
        expect(
          noticeFill(tester, friendlyErrorFor(refusal, _l10n)),
          AppColors.light.error,
        );
      });
    },
  );

  testWidgets('two new projects, one after the other, have different keys', (
    tester,
  ) async {
    when(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
        clientKey: any(named: 'clientKey'),
      ),
    ).thenAnswer((_) async => _created);
    await openSheet(tester);
    await fill(tester);
    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle(const Duration(seconds: 30));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await fill(tester);
    await tester.tap(find.text(_l10n.project_createProject));
    await tester.pumpAndSettle();

    final [first, second] = sentKeys();
    expect(first, isA<String>());
    expect(second, isA<String>());
    expect(second, isNot(first));
  });

  testWidgets('while it creates the sheet cannot be left', (tester) async {
    final held = Completer<Project>();
    when(
      () => repo.createProject(
        name: any(named: 'name'),
        languageId: any(named: 'languageId'),
        description: any(named: 'description'),
        clientKey: any(named: 'clientKey'),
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

  Finder field(int fromEnd) {
    final fields = find.byType(TextFormField);
    return fields.at(fields.evaluate().length - fromEnd);
  }

  Future<void> add(WidgetTester tester, {String? name, String? code}) async {
    if (name != null) await tester.enterText(field(2), name);
    if (code != null) await tester.enterText(field(1), code);
    await tester.tap(find.text(_l10n.project_addLanguage));
    await tester.pumpAndSettle();
  }

  Future<void> openNewLanguage(WidgetTester tester) async {
    await openSheet(tester);
    await openLanguages(tester);
    await tester.tap(find.text(_l10n.project_addNewLanguage));
    await tester.pumpAndSettle();
  }

  Future<Language> createsLanguage() => repo.createLanguage(
    name: any(named: 'name'),
    code: any(named: 'code'),
  );

  testWidgets('«Add «Kosraeano»» opens the sheet with that name, and «Add» '
      'returns to the new project with the language chosen', (tester) async {
    const kosraean = Language(id: 'k1', name: 'Kosraeano', code: 'kos');
    when(createsLanguage).thenAnswer((_) async => kosraean);
    await openSheet(tester);
    await openLanguages(tester);
    await search(tester, 'Kosraeano');

    await tester.tap(find.text(_l10n.project_addAsNewLanguage('Kosraeano')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(field(2)).controller!.text,
      'Kosraeano',
    );
    await add(tester, name: ' Kosraeano ', code: ' KOS ');

    verify(() => repo.createLanguage(name: 'Kosraeano', code: 'kos')).called(1);
    expect(find.text(_l10n.project_addLanguageTitle), findsNothing);
    expect(find.text(_l10n.project_searchLanguages), findsNothing);
    expect(find.text(_l10n.project_createProject), findsOneWidget);
    expect(find.text('Kosraeano'), findsOneWidget);
    expect(container.read(projectNotifierProvider).languages, [
      _terena,
      kosraean,
    ]);
  });

  testWidgets('a code too long says so under the field and nothing is sent', (
    tester,
  ) async {
    await openNewLanguage(tester);
    expect(tester.widget<TextFormField>(field(2)).controller!.text, isEmpty);

    await add(tester, name: 'Kosraeano', code: 'kaing');
    await add(tester, code: 'kain');

    expect(find.text(_l10n.project_languageCodeTooLong), findsOneWidget);
    expect(find.text(_l10n.project_languageCodeHelp), findsNothing);
    verifyNever(createsLanguage);
  });

  testWidgets('the server refuses a language: the sheet keeps what was typed', (
    tester,
  ) async {
    const refusal = ServerException(statusCode: 500);
    when(createsLanguage).thenThrow(refusal);
    await openNewLanguage(tester);

    await add(tester, name: 'Kosraeano', code: 'kos');

    expect(find.text(_l10n.project_addLanguageTitle), findsOneWidget);
    expect(find.text('Kosraeano'), findsOneWidget);
    expect(find.text('kos'), findsOneWidget);
    expect(
      noticeFill(tester, friendlyErrorFor(refusal, _l10n)),
      AppColors.light.error,
    );
    await tester.pump(MotionScale.noticeStayMax);
    await tester.pumpAndSettle();
    await add(tester);
    verify(createsLanguage).called(2);
  });

  testWidgets('the close disc of a new language goes back to the list', (
    tester,
  ) async {
    await openNewLanguage(tester);

    await tester.tap(find.byType(RoundButton).last);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.project_addLanguageTitle), findsNothing);
    expect(find.text(_l10n.project_searchLanguages), findsOneWidget);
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
