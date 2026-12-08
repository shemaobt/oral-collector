import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/app_rule.dart';
import 'package:oral_collector/shared/widgets/app_table.dart';
import 'package:oral_collector/shared/widgets/app_tile.dart';
import 'package:oral_collector/shared/widgets/pressable.dart';

const _columns = [
  AppTableColumn.share('Name', 1),
  AppTableColumn.fixed('Count', 100),
];

void _open() {}

const _rows = [
  AppTableRow(cells: [Text('Atos'), Text('8')], onTap: _open),
];

Future<void> _show(WidgetTester tester, Widget table) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: SingleChildScrollView(child: table)),
  ),
);

void main() {
  for (final (measure, table, side, last, rule, height) in [
    (
      'default',
      const AppTable(columns: _columns, rows: _rows),
      18.0,
      118.0,
      14.0,
      58.0,
    ),
    (
      'plain',
      const AppTable.plain(columns: _columns, rows: _rows),
      20.0,
      88.0,
      4.0,
      46.0,
    ),
  ]) {
    testWidgets('the $measure table keeps its own measure', (tester) async {
      await _show(tester, table);

      final card = tester.getRect(find.byType(AppTile));
      final name = tester.getRect(find.text('Atos'));
      final count = tester.getRect(find.text('Count'));
      expect(name.left - card.left, side);
      expect(card.right - count.left, last);
      expect(
        count.left -
            tester
                .getRect(
                  find
                      .ancestor(
                        of: find.text('Atos'),
                        matching: find.byType(Align),
                      )
                      .first,
                )
                .right,
        16,
      );
      expect(tester.getRect(find.byType(AppRule)).left - card.left, rule);
      expect(tester.getSize(find.byType(Pressable)).height, height);
    });
  }

  testWidgets('the default heading sits 14 down, its rule 10 under it, and '
      'the card ends 4 under the last row', (tester) async {
    await _show(tester, const AppTable(columns: _columns, rows: _rows));

    final card = tester.getRect(find.byType(AppTile));
    final heading = tester.getRect(find.text('Name'));
    expect(heading.top - card.top, 14);
    expect(tester.getRect(find.byType(AppRule)).top - heading.bottom, 10);
    expect(card.bottom - tester.getRect(find.byType(Pressable)).bottom, 4);
  });

  testWidgets('a fixed column shows its own heading in place of its label', (
    tester,
  ) async {
    await _show(
      tester,
      const AppTable.plain(
        columns: [
          AppTableColumn.share('Name', 1),
          AppTableColumn.fixed('Count', 100, heading: Icon(Icons.check)),
        ],
        rows: _rows,
      ),
    );

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Count'), findsNothing);
  });

  testWidgets('a row with no tap leaves a button in a cell pressable', (
    tester,
  ) async {
    var pressed = 0;
    await _show(
      tester,
      AppTable.plain(
        columns: _columns,
        rows: [
          AppTableRow(
            cells: [
              const Text('Atos'),
              TextButton(onPressed: () => pressed++, child: const Text('Go')),
            ],
          ),
        ],
      ),
    );

    await tester.tap(find.text('Go'));

    expect(pressed, 1);
  });

  testWidgets('the plain heading row is 43 high', (tester) async {
    await _show(tester, const AppTable.plain(columns: _columns, rows: _rows));

    expect(
      tester.getRect(find.byType(AppRule)).top -
          tester.getRect(find.byType(AppTile)).top,
      4 + 43,
    );
  });

  testWidgets('a column that fits its text measures it again when its font '
      'arrives', (tester) async {
    await _show(
      tester,
      const AppTable.plain(
        columns: [
          AppTableColumn.share('Name', 20),
          AppTableColumn.share('N', 1, fits: true),
        ],
        rows: [
          AppTableRow(
            cells: [
              Text('Atos'),
              Text('1111111111', style: TextStyle(fontFamily: 'Late')),
            ],
          ),
        ],
      ),
    );
    final bytes = File('assets/fonts/Geist-Medium.ttf').readAsBytesSync();
    await (FontLoader(
      'Late',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage({'type': 'fontsChange'}),
      null,
    );
    await tester.pumpAndSettle();

    final cell = find.text('1111111111');
    expect(tester.getSize(cell).width, lessThan(150));
    final column = find.ancestor(of: cell, matching: find.byType(Align)).first;
    expect(
      tester.getSize(column).width,
      moreOrLessEquals(tester.getSize(cell).width + 32, epsilon: 1),
    );
  });
}
