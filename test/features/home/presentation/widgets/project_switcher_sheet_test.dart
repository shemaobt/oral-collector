import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/home/presentation/widgets/project_switcher_sheet.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../support/text_scale.dart';

const _p1 = Project(
  id: 'p1',
  name: 'Kaingang · Rute',
  languageId: 'l1',
  languageName: 'Kaingang',
);
const _p2 = Project(id: 'p2', name: 'Guarani', languageId: 'l2');

class _HeldProjects extends ProjectNotifier {
  @override
  ProjectState build() =>
      const ProjectState(projects: [_p1, _p2], activeProject: _p1);
}

Future<ProviderContainer> _openSheet(
  WidgetTester tester, {
  bool canCreate = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  await pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    overrides: [
      projectNotifierProvider.overrideWith(_HeldProjects.new),
      canCreateProjectProvider.overrideWithValue(canCreate),
    ],
    child: Builder(
      builder: (context) => TextButton(
        onPressed: () => showAppSheet<void>(
          context: context,
          builder: (_) =>
              ProjectSwitcherSheet(onViewProject: () {}, onNewProject: () {}),
        ),
        child: const Text('open'),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
}

void main() {
  for (final (label, chosen) in [
    ('Guarani', _p2),
    ('Kaingang · Rute, Kaingang', _p1),
  ]) {
    testWidgets(
      'a tap on "$label" closes the sheet and ${chosen.id} is active',
      (tester) async {
        final container = await _openSheet(tester);
        await tester.tap(find.bySemanticsLabel(label));
        await tester.pumpAndSettle();

        expect(find.text('Trocar projeto'), findsNothing);
        expect(container.read(projectNotifierProvider).activeProject, chosen);
      },
    );
  }

  for (final (who, canCreate) in [
    ('whoever can create', true),
    ('a member', false),
  ]) {
    testWidgets('«Novo projeto» is ${canCreate ? '' : 'not '}offered to $who', (
      tester,
    ) async {
      await _openSheet(tester, canCreate: canCreate);
      expect(
        find.text('Novo projeto'),
        canCreate ? findsOneWidget : findsNothing,
      );
    });
  }
}
