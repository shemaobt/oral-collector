import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/admin/domain/entities/admin_stats.dart';
import 'package:oral_collector/features/admin/presentation/widgets/overview_section.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/clay_bar.dart';

Future<void> _show(
  WidgetTester tester, {
  AdminStats? stats,
  bool wide = true,
}) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: OverviewSection(stats: stats, wide: wide),
      ),
    ),
  );
}

void main() {
  testWidgets('wide, the five numbers share one row: same width, 12 apart, in '
      'the order of the board', (tester) async {
    await _show(
      tester,
      stats: const AdminStats(
        totalProjects: 4,
        totalLanguages: 3,
        totalRecordings: 226,
        totalDurationSeconds: 17 * 3600 + 45 * 60,
        activeUsers: 18,
      ),
    );

    final blocks = [
      '4 projetos',
      '3 idiomas',
      '226 gravações',
      '17 horas e 45 minutos gravados ao todo',
      '18 pessoas ativas',
    ].map((heard) => tester.getRect(find.bySemanticsLabel(heard))).toList();
    for (final (i, block) in blocks.indexed.skip(1)) {
      expect(block.top, blocks.first.top);
      expect(block.width, closeTo(blocks.first.width, 0.01));
      expect(block.left, closeTo(blocks[i - 1].right + 12, 0.01));
    }
    expect(tester.getTopLeft(find.text('projetos')).dx - blocks.first.left, 18);
    expect(
      tester.getTopLeft(find.text('projetos')).dy - blocks.first.top,
      greaterThanOrEqualTo(18),
    );
  });

  testWidgets('wide, before the numbers come each block is one still number', (
    tester,
  ) async {
    await _show(tester);

    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    expect(find.byType(ClayBar), findsNWidgets(10));
  });
}
