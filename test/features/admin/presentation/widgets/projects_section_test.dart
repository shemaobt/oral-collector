import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/admin/presentation/widgets/projects_section.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../../support/text_scale.dart';

Project _project(
  String name, {
  String? language,
  int members = 0,
  int recordings = 0,
  double seconds = 0,
}) => Project(
  id: name,
  name: name,
  languageId: 'l1',
  languageName: language,
  memberCount: members,
  recordingCount: recordings,
  totalDurationSeconds: seconds,
);

Future<void> _show(
  WidgetTester tester,
  List<Project> projects, {
  bool unknown = false,
  bool wide = false,
}) async {
  tester.view.physicalSize = kPhoneSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProjectsSection(
            projects: projects,
            unknown: unknown,
            wide: wide,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the phone lists every project under their count, each with its '
      'language, members, recordings and hours', (tester) async {
    await _show(tester, [
      _project(
        'Atos',
        language: 'Kosraean',
        members: 8,
        recordings: 124,
        seconds: 40200,
      ),
      _project('Rute', members: 2),
      _project('Jonas', language: 'Hiri Motu', members: 1, recordings: 1),
    ]);

    expect(find.text('Todos os projetos'), findsOneWidget);
    expect(find.text('3 projetos'), findsOneWidget);
    final down = [
      'Atos',
      'Kosraean',
      '8 membros · 124 gravações · 11 h 10 min',
      'Rute',
      'Idioma desconhecido',
      '2 membros · nenhuma gravação',
      'Jonas',
      'Hiri Motu',
      '1 membro · 1 gravação · 0 min',
    ].map((words) => tester.getTopLeft(find.text(words)).dy).toList();
    expect(down, [...down]..sort());
    expect(
      find.bySemanticsLabel(RegExp('124 gravações · 11 horas e 10 minutos')),
      findsOneWidget,
    );
  });

  testWidgets('with no project the phone says there is none yet', (
    tester,
  ) async {
    await _show(tester, const []);

    expect(find.text('Ainda não há projetos.'), findsOneWidget);
    expect(find.text('Todos os projetos'), findsNothing);
  });

  for (final wide in [false, true]) {
    testWidgets('an empty list that is only unknown does not say there is '
        'none yet (wide: $wide)', (tester) async {
      await _show(tester, const [], unknown: true, wide: wide);

      expect(find.text('Ainda não há projetos.'), findsNothing);
    });
  }
}
