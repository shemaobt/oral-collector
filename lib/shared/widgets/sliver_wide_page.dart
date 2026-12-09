import 'dart:math';

import 'package:flutter/widgets.dart';

class SliverWidePage extends StatelessWidget {
  const SliverWidePage({required this.slivers, super.key});

  static const double contentWidth = 1100;
  static const double pageSides = 40;

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) => SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: max(
          0,
          (constraints.crossAxisExtent - contentWidth - pageSides) / 2,
        ),
      ),
      sliver: SliverMainAxisGroup(slivers: slivers),
    ),
  );
}
