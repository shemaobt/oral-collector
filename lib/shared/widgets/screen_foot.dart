import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

const double _top = 12;
const double _side = 16;
const double _gap = 12;

class ScreenFoot extends StatelessWidget {
  const ScreenFoot({super.key, required this.children, this.shares});

  final List<Widget> children;
  final List<int>? shares;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    final shares = this.shares;
    assert(
      shares == null || shares.length == children.length,
      'ScreenFoot needs one share per child: '
      '${shares.length} shares for ${children.length} children.',
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.of(context).background,
        border: Border(top: BorderSide(color: AppColors.of(context).border)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(_side, _top, _side, math.max(_top, inset)),
        child: Row(
          spacing: _gap,
          children: [
            for (var i = 0; i < children.length; i++)
              Expanded(flex: shares?[i] ?? 1, child: children[i]),
          ],
        ),
      ),
    );
  }
}
