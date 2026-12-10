import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/wide_page_sides.dart';

class TrimWebColumns extends StatelessWidget {
  const TrimWebColumns({super.key, required this.first, required this.second});

  static const double secondDrop = 130;

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < AppShell.wideBreakpoint) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          SpacingScale.s16,
          SpacingScale.s20,
          SpacingScale.s16,
          AppShell.scrollPaddingFor(context),
        ),
        child: Column(
          spacing: SpacingScale.s28,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, second],
        ),
      );
    }
    return WidePageSides(
      builder: (context, start, end) => Row(
        spacing: SpacingScale.s28,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(
                start,
                SpacingScale.s20,
                0,
                SpacingScale.s40,
              ),
              child: first,
            ),
          ),
          SizedBox(
            width: 360 + end,
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.only(
                top: SpacingScale.s20 + secondDrop,
                end: end,
                bottom: SpacingScale.s40,
              ),
              child: second,
            ),
          ),
        ],
      ),
    );
  }
}
