import 'package:flutter/material.dart';

import 'app_rule.dart';
import 'app_tile.dart';
import 'pressable.dart';

const double _columnGap = 16;
const double _rowHeight = 58;
const double _rowSide = 4;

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
  const AppTable({super.key, required this.columns, required this.rows});

  final List<AppTableColumn> columns;
  final List<AppTableRow> rows;

  Widget _line(List<Widget> cells) => Row(
    spacing: _columnGap,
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
    child: cell,
  );

  @override
  Widget build(BuildContext context) {
    final heading = DataTableTheme.of(context).headingTextStyle;
    return AppTile(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(_rowSide, 12, _rowSide, 10),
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
          for (final row in rows) ...[
            const AppRule(),
            Pressable(
              onTap: row.onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _rowHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _rowSide),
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
