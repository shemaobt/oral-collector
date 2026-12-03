import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_update.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/widgets/edit_project_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';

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

  setUpAll(() => registerFallbackValue(const ProjectUpdate()));

  setUp(() => repo = _MockProjectRepository());

  Future<void> openSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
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
                onPressed: () =>
                    showEditProjectSheet(context, project: _project),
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
}
