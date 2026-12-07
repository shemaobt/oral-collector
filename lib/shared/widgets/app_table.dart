import 'package:flutter/material.dart';

import 'app_rule.dart';
import 'app_tile.dart';
import 'pressable.dart';

class _Measure {
  const _Measure({
    required this.card,
    required this.line,
    required this.gap,
    required this.cell,
    required this.heading,
    required this.headingHeight,
    required this.row,
  });

  final EdgeInsets card;
  final double line;
  final double gap;
  final double cell;
  final EdgeInsets heading;
  final double headingHeight;
  final double row;
}

const _roomy = _Measure(
  card: EdgeInsets.fromLTRB(14, 2, 14, 4),
  line: 4,
  gap: 16,
  cell: 0,
  heading: EdgeInsets.fromLTRB(4, 12, 4, 10),
  headingHeight: 0,
  row: 58,
);

const _plain = _Measure(
  card: EdgeInsets.all(4),
  line: 0,
  gap: 0,
  cell: 16,
  heading: EdgeInsets.zero,
  headingHeight: 43,
  row: 46,
);

class AppTableColumn {
  const AppTableColumn.fixed(this.label, double this.width, {this.end = false})
    : parts = 0;
  const AppTableColumn.share(this.label, this.parts, {this.end = false})
    : width = null;

  final String label;
  final double? width;
  final int parts;
  final bool end;
}

class AppTableRow {
  const AppTableRow({required this.cells, this.onTap});

  final List<Widget> cells;
  final VoidCallback? onTap;
}

class AppTable extends StatelessWidget {
  const AppTable({super.key, required this.columns, required this.rows})
    : _measure = _roomy;
  const AppTable.plain({super.key, required this.columns, required this.rows})
    : _measure = _plain;

  final List<AppTableColumn> columns;
  final List<AppTableRow> rows;
  final _Measure _measure;

  Widget _line(List<Widget> cells) => Row(
    spacing: _measure.gap,
    children: [
      for (final (i, column) in columns.indexed)
        if (column.width case final width?)
          SizedBox(width: width, child: _cell(column, cells[i]))
        else
          Expanded(flex: column.parts, child: _cell(column, cells[i])),
    ],
  );

  Widget _cell(AppTableColumn column, Widget cell) => Align(
    alignment: column.end
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: _measure.cell),
      child: cell,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final heading = DataTableTheme.of(context).headingTextStyle;
    return AppTile(
      padding: _measure.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: _measure.headingHeight),
            child: Padding(
              padding: _measure.heading,
              child: _line([
                for (final column in columns)
                  Text(
                    column.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: heading,
                  ),
              ]),
            ),
          ),
          for (final row in rows) ...[
            const AppRule(),
            Pressable(
              onTap: row.onTap,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: _measure.row),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _measure.line),
                  child: _line(row.cells),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
