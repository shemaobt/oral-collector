import 'dart:math' as math;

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
  const AppTableColumn.fixed(
    this.label,
    double this.width, {
    this.end = false,
    this.heading,
  }) : parts = 0,
       fits = false;
  const AppTableColumn.share(
    this.label,
    this.parts, {
    this.end = false,
    this.fits = false,
  }) : width = null,
       heading = null;

  final String label;
  final Widget? heading;
  final double? width;
  final int parts;
  final bool end;
  final bool fits;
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

  List<double> _minimums(BuildContext context, TextStyle? heading) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    );
    double wide(String text, TextStyle? style) {
      var shown = DefaultTextStyle.of(context).style.merge(style);
      if (MediaQuery.boldTextOf(context)) {
        shown = shown.copyWith(fontWeight: FontWeight.bold);
      }
      painter
        ..text = TextSpan(text: text, style: shown)
        ..layout();
      return painter.width.ceilToDouble() + 2 * _measure.cell;
    }

    final minimums = [
      for (final (i, column) in columns.indexed)
        if (column.fits)
          [
            wide(column.label, heading),
            for (final row in rows)
              if (row.cells[i] case Text(:final data?, :final style))
                wide(data, style),
          ].reduce(math.max)
        else
          0.0,
    ];
    painter.dispose();
    return minimums;
  }

  Widget _line(List<Widget> cells, List<double> minimums) => LayoutBuilder(
    builder: (context, constraints) {
      final widths = _widths(
        constraints.maxWidth - _measure.gap * (columns.length - 1),
        minimums,
      );
      return Row(
        spacing: _measure.gap,
        children: [
          for (final (i, column) in columns.indexed)
            SizedBox(width: widths[i], child: _cell(column, cells[i])),
        ],
      );
    },
  );

  List<double> _widths(double room, List<double> minimums) {
    final held = {for (final (i, column) in columns.indexed) i: ?column.width};
    while (true) {
      var free = room;
      var parts = 0;
      for (final (i, column) in columns.indexed) {
        free -= held[i] ?? 0;
        if (!held.containsKey(i)) parts += column.parts;
      }
      final widths = [
        for (final (i, column) in columns.indexed)
          held[i] ?? free * column.parts / parts,
      ];
      final short = [
        for (final (i, width) in widths.indexed)
          if (width < minimums[i]) i,
      ];
      if (short.isEmpty) return widths;
      for (final i in short) {
        held[i] = minimums[i];
      }
    }
  }

  Widget _cell(AppTableColumn column, Widget cell) => Align(
    alignment: column.end
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: _measure.cell),
      child: cell,
    ),
  );

  Widget _pressed(VoidCallback? onTap, Widget row) =>
      onTap == null ? row : Pressable(onTap: onTap, child: row);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _table(context),
  );

  Widget _table(BuildContext context) {
    final heading = DataTableTheme.of(context).headingTextStyle;
    final minimums = _minimums(context, heading);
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
                  column.heading ??
                      Text(
                        column.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: heading,
                      ),
              ], minimums),
            ),
          ),
          for (final row in rows) ...[
            const AppRule(),
            _pressed(
              row.onTap,
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: _measure.row),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _measure.line),
                  child: _line(row.cells, minimums),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
