import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/project_settings_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storytellers_section.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/router_app.dart';

final _l10n = AppLocalizationsEn();

Storyteller _storyteller(String id, String name, {required String createdBy}) =>
    Storyteller(
      id: id,
      projectId: 'p1',
      name: name,
      sex: StorytellerSex.female,
      externalAcceptanceConfirmed: true,
      createdByUserId: createdBy,
      createdAt: DateTime(2026, 1, 1),
    );

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  Future<void> fetch(String projectId) async =>
      state = ProjectStorytellersState(
        projectId: projectId,
        storytellers: [
          _storyteller('s1', 'Ana Mbala', createdBy: 'u1'),
          _storyteller('s2', 'Beto Nzinga', createdBy: 'u2'),
        ],
      );
}

class _SilentRepo implements ProjectRepository {
  @override
  Future<Never> getProject(String id) => Completer<Never>().future;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(
  WidgetTester tester, {
  double width = 1024,
  bool web = false,
  bool manager = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  await pumpApp(
    tester,
    at: '/project/p1/settings',
    size: Size(width, 998),
    settled: false,
    overrides: [
      isWebPlatformProvider.overrideWithValue(web),
      canManageProjectProvider('p1').overrideWithValue(manager),
      projectRepositoryProvider.overrideWithValue(_SilentRepo()),
      projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
    ],
  );
  await _frames(tester);
}

void main() {
  testWidgets('from 1024 px the page holds the storytellers and the hours', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Ana Mbala'), findsOneWidget);
    expect(find.text(_l10n.projectHours_lead), findsOneWidget);
    expect(find.text(_l10n.storyteller_title), findsOneWidget);
    expect(find.text(_l10n.projectHours_title), findsOneWidget);
  });

  testWidgets('a member opens their own storyteller and no other', (
    tester,
  ) async {
    await _pump(tester, width: 1280);

    await tester.tap(find.text('Beto Nzinga'));
    await _frames(tester);
    expect(find.byType(StorytellerForm), findsNothing);

    await tester.tap(find.text('Ana Mbala'));
    await _frames(tester);
    expect(find.byType(StorytellerForm), findsOneWidget);
    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
  });

  testWidgets('a member adds a storyteller from the page', (tester) async {
    await _pump(tester, width: 1280);

    expect(find.text(_l10n.projectSettings_edit), findsNothing);
    expect(find.text(_l10n.common_invite), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(StorytellersSection),
        matching: find.text(_l10n.storyteller_createTitle),
      ),
    );
    await _frames(tester);

    final form = tester.widget<StorytellerForm>(find.byType(StorytellerForm));
    expect(form.isEdit, isFalse);
    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
  });

  testWidgets('a manager has «Edit», «Invite» and «New storyteller»', (
    tester,
  ) async {
    await _pump(tester, width: 1280, manager: true);

    expect(find.text(_l10n.projectSettings_edit), findsOneWidget);
    expect(find.text(_l10n.common_invite), findsOneWidget);
    expect(find.text(_l10n.storyteller_createTitle), findsOneWidget);
  });

  testWidgets('on the web a row and «New storyteller» close back to the page', (
    tester,
  ) async {
    await _pump(tester, web: true, manager: true);

    for (final door in ['Beto Nzinga', _l10n.storyteller_createTitle]) {
      await tester.tap(find.text(door));
      await _frames(tester);
      expect(find.byType(StorytellerFormScreen), findsNothing);
      await tester.tap(find.bySemanticsLabel('Close'));
      await _frames(tester);

      expect(find.byType(ProjectSettingsScreen), findsOneWidget);
      expect(find.byType(StorytellerForm), findsNothing);
    }
  });

  testWidgets('at 1023 px the page keeps its two doors', (tester) async {
    await _pump(tester, width: 1023);

    expect(find.text('Ana Mbala'), findsNothing);
    expect(find.text(_l10n.projectHours_lead), findsNothing);
    expect(find.text(_l10n.storyteller_title), findsOneWidget);
    expect(find.text(_l10n.projectHours_title), findsOneWidget);
  });
}
