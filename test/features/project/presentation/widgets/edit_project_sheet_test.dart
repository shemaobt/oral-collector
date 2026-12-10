import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_update.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/widgets/edit_project_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';

import '../../../../support/notice_fill.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

final _l10n = AppLocalizationsEn();
const _project = Project(
  id: 'p1',
  name: 'Original Name',
  languageId: 'l1',
  description: 'Old description',
);

void main() {
  late _MockProjectRepository repo;
  late List<(String, String?)> saved;

  setUpAll(() => registerFallbackValue(const ProjectUpdate()));

  setUp(() {
    repo = _MockProjectRepository();
    saved = [];
  });

  Future<void> openSheet(WidgetTester tester, {double width = 390}) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [projectRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showEditProjectSheet(
                  context,
                  project: _project,
                  onSaved: (name, description) =>
                      saved.add((name, description)),
                ),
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

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text(_l10n.common_save));
    await tester.pumpAndSettle();
  }

  testWidgets('sends the trimmed name and a cleared description, and closes', (
    tester,
  ) async {
    when(
      () => repo.updateProject(any(), any()),
    ).thenAnswer((_) async => _project);
    await openSheet(tester);

    await tester.enterText(find.byType(TextFormField).first, '  New Name ');
    await tester.enterText(find.byType(TextFormField).last, '');
    await save(tester);

    final sent =
        verify(() => repo.updateProject('p1', captureAny())).captured.single
            as ProjectUpdate;
    expect(sent.toJson(), {'name': 'New Name', 'description': null});
    expect(find.text(_l10n.projectSettings_editTitle), findsNothing);
  });

  testWidgets('an empty name is asked for and nothing is sent', (tester) async {
    await openSheet(tester);

    await tester.enterText(find.byType(TextFormField).first, '   ');
    await save(tester);

    expect(find.text(_l10n.project_projectNameRequired), findsOneWidget);
    verifyNever(() => repo.updateProject(any(), any()));
  });

  testWidgets('saving with nothing changed closes and sends nothing', (
    tester,
  ) async {
    await openSheet(tester);

    await save(tester);

    expect(find.text(_l10n.projectSettings_editTitle), findsNothing);
    verifyNever(() => repo.updateProject(any(), any()));
  });

  testWidgets('a saved change says so and hands back only the new details', (
    tester,
  ) async {
    when(() => repo.updateProject(any(), any())).thenAnswer(
      (_) async => const Project(id: 'p1', name: 'New Name', languageId: 'l1'),
    );
    await openSheet(tester);

    await tester.enterText(find.byType(TextFormField).first, 'New Name');
    await save(tester);

    expect(
      noticeFill(tester, _l10n.projectSettings_updated),
      AppColors.light.primary,
    );
    expect(saved, [('New Name', 'Old description')]);
  });

  testWidgets('a refused save keeps the sheet and what was typed', (
    tester,
  ) async {
    when(
      () => repo.updateProject(any(), any()),
    ).thenThrow(const ServerException(statusCode: 500));
    await openSheet(tester);

    await tester.enterText(find.byType(TextFormField).first, 'New Name');
    await save(tester);

    expect(find.text(_l10n.projectSettings_editTitle), findsOneWidget);
    expect(find.text('New Name'), findsOneWidget);
    expect(
      noticeFill(tester, _l10n.projectSettings_saveFailed),
      AppColors.light.error,
    );
    expect(find.text(_l10n.projectSettings_updated), findsNothing);
    expect(saved, isEmpty);
  });

  testWidgets('while it saves, «Salvar» is off and nothing spins', (
    tester,
  ) async {
    final answer = Completer<Project>();
    when(
      () => repo.updateProject(any(), any()),
    ).thenAnswer((_) => answer.future);
    await openSheet(tester);

    await tester.enterText(find.byType(TextFormField).first, 'New Name');
    await tester.tap(find.text(_l10n.common_save));
    await tester.pump();

    await tester.tap(find.text(_l10n.common_save));
    await tester.pump();

    verify(() => repo.updateProject(any(), any())).called(1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    answer.complete(_project);
    await tester.pumpAndSettle();
  });

  testWidgets('a swipe while saving leaves the sheet and what was typed', (
    tester,
  ) async {
    final answer = Completer<Project>();
    when(
      () => repo.updateProject(any(), any()),
    ).thenAnswer((_) => answer.future);
    await openSheet(tester);
    await tester.enterText(find.byType(TextFormField).first, 'New Name');
    await tester.tap(find.text(_l10n.common_save));
    await tester.pump();

    await tester.fling(
      find.text(_l10n.projectSettings_editTitle),
      const Offset(0, 500),
      2000,
    );
    await tester.pumpAndSettle();
    answer.completeError(const ServerException(statusCode: 500));
    await tester.pumpAndSettle();

    expect(
      find.text(_l10n.projectSettings_editTitle).hitTestable(),
      findsOneWidget,
    );
    expect(find.text('New Name').hitTestable(), findsOneWidget);
  });

  testWidgets('the wide window closes by «Cancelar», with no close disc', (
    tester,
  ) async {
    await openSheet(tester, width: 1280);
    expect(find.bySemanticsLabel(_l10n.common_close), findsNothing);

    await tester.tap(find.text(_l10n.common_cancel));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.projectSettings_editTitle), findsNothing);
    verifyNever(() => repo.updateProject(any(), any()));
  });
}
