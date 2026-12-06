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
  DateTime? created,
}) => Project(
  id: name,
  name: name,
  languageId: 'l1',
  languageName: language,
  memberCount: members,
  recordingCount: recordings,
  totalDurationSeconds: seconds,
  createdAt: created,
);

Future<void> _show(
  WidgetTester tester,
  List<Project> projects, {
  bool wide = false,
}) async {
  tester.view.physicalSize = wide ? const Size(1280, 800) : kPhoneSize;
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
          child: ProjectsSection(projects: projects, wide: wide),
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

  testWidgets('the wide table has a row per project, the numbers at the end, '
      'a dash for no language, 0 min for none and the date in short month', (
    tester,
  ) async {
    await _show(tester, [
      _project(
        'Atos',
        language: 'Kosraean',
        members: 8,
        recordings: 124,
        seconds: 40200,
        created: DateTime(2026, 3, 12),
      ),
      _project('Rute', members: 2),
    ], wide: true);

    expect(find.text('Projetos'), findsOneWidget);
    for (final heading in [
      'Projeto',
      'Idioma',
      'Membros',
      'Gravações',
      'Duração',
      'Criado em',
    ]) {
      expect(find.text(heading), findsOneWidget);
    }
    expect(find.text('Todos os projetos'), findsNothing);
    expect(find.text('12 mar 2026'), findsOneWidget);
    expect(find.text('11 h 10 min'), findsOneWidget);
    expect(find.text('0 min'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('Atos'), findsOneWidget);
    expect(
      tester.getTopRight(find.text('8')).dx,
      tester.getTopRight(find.text('Membros')).dx,
    );
    expect(
      tester.getTopLeft(find.text('Kosraean')).dx,
      tester.getTopLeft(find.text('Idioma')).dx,
    );
    final heading = tester.widget<Text>(find.text('Idioma')).style;
    expect(heading?.fontSize, 13);
    expect(heading?.fontWeight, FontWeight.w600);
    expect(
      heading?.color,
      isNot(tester.widget<Text>(find.text('Atos')).style?.color),
    );
    final name = tester.widget<Text>(find.text('Atos')).style;
    expect(name?.fontWeight, FontWeight.w600);
  });
}
