import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'app_tile.dart';

class RowGroup extends StatelessWidget {
  const RowGroup({
    super.key,
    required this.children,
    this.padding = AppTile.defaultPadding,
    this.card = true,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final bool card;

  @override
  Widget build(BuildContext context) {
    final line = AppColors.of(context).border;
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: line),
          children[i],
        ],
      ],
    );
    return card ? AppTile(padding: padding, child: rows) : rows;
  }
}
