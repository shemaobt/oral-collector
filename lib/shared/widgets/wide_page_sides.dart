import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/theme/tokens.dart';
import 'sliver_wide_page.dart';

class WidePageSides extends StatelessWidget {
  const WidePageSides({
    required this.builder,
    this.start = SpacingScale.s28,
    this.end = SpacingScale.s12,
    super.key,
  });

  final double start;
  final double end;
  final Widget Function(BuildContext context, double start, double end) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gutter =
          (constraints.maxWidth -
              SliverWidePage.contentWidth -
              SliverWidePage.pageSides) /
          2;
      return builder(
        context,
        max(start, gutter + SpacingScale.s28),
        max(end, gutter + SpacingScale.s12),
      );
    },
  );
}
