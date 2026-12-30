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
  bool failed = false,
  bool wide = false,
  VoidCallback? onRetry,
  String code = 'pt',
}) async {
  tester.view.physicalSize = kPhoneSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      locale: Locale(code),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProjectsSection(
            projects: projects,
            unknown: unknown,
            failed: failed,
            wide: wide,
            onRetry: onRetry,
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
      _project('Rute', members: 3),
      _project('Jonas', language: 'Hiri Motu', members: 1, recordings: 1),
      _project('Ester', language: 'Tok Pisin'),
    ]);

    expect(find.text('Todos os projetos'), findsOneWidget);
    expect(find.text('4 projetos'), findsOneWidget);
    final down = [
      'Atos',
      'Kosraean',
      '8 membros · 124 gravações · 11 h 10 min',
      'Rute',
      'Idioma desconhecido',
      '3 membros · nenhuma gravação',
      'Jonas',
      'Hiri Motu',
      '1 membro · 1 gravação · 0 min',
      'Ester',
      'Tok Pisin',
      '0 membros · nenhuma gravação',
    ].map((words) => tester.getTopLeft(find.text(words)).dy).toList();
    expect(down, [...down]..sort());
    expect(
      find.bySemanticsLabel(RegExp('124 gravações · 11 horas e 10 minutos')),
      findsOneWidget,
    );
  });

  for (final (code, none, one, three) in [
    ('fr', '0 membres', '1 membre', '3 membres'),
    ('hi', '0 सदस्य', '1 सदस्य', '3 सदस्य'),
  ]) {
    testWidgets('a project with no members never says it has one ($code)', (
      tester,
    ) async {
      await _show(tester, [
        _project('Ester'),
        _project('Jonas', members: 1),
        _project('Rute', members: 3),
      ], code: code);

      for (final members in [none, one, three]) {
        expect(find.textContaining(RegExp('^$members ·')), findsOneWidget);
      }
    });
  }

  testWidgets('with no project the phone says there is none yet', (
    tester,
  ) async {
    await _show(tester, const []);

    expect(find.text('Ainda não há projetos.'), findsOneWidget);
    expect(find.text('Todos os projetos'), findsNothing);
  });

  testWidgets('projects held stay when the next load failed', (tester) async {
    await _show(tester, [_project('Atos')], unknown: true, failed: true);

    expect(find.text('Atos'), findsOneWidget);
    expect(find.textContaining('Não deu para carregar'), findsNothing);
  });

  for (final wide in [false, true]) {
    testWidgets('an empty list that is only unknown does not say there is '
        'none yet (wide: $wide)', (tester) async {
      await _show(tester, const [], unknown: true, wide: wide);

      expect(find.text('Ainda não há projetos.'), findsNothing);
    });

    testWidgets('with nothing held, projects that failed to load say so in '
        'the list\'s place (wide: $wide)', (tester) async {
      await _show(tester, const [], unknown: true, failed: true, wide: wide);

      expect(
        find.text(
          'Não deu para carregar os projetos. Puxe para tentar de novo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Tentar de novo'), findsNothing);
      expect(find.text('Ainda não há projetos.'), findsNothing);
    });

    testWidgets('on the web the failed card names no pull, and its button '
        'asks again (wide: $wide)', (tester) async {
      var asked = 0;
      await _show(
        tester,
        const [],
        unknown: true,
        failed: true,
        wide: wide,
        onRetry: () => asked++,
      );

      expect(find.text('Não deu para carregar os projetos.'), findsOneWidget);
      await tester.tap(find.text('Tentar de novo'));
      expect(asked, 1);
    });
  }
}
