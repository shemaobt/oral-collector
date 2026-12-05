import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_shell.dart';

class TrimWebColumns extends StatelessWidget {
  const TrimWebColumns({
    super.key,
    required this.first,
    required this.second,
    required this.foot,
  });

  final Widget first;
  final Widget second;
  final Widget foot;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < AppShell.wideBreakpoint) {
      return Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                SpacingScale.s16,
                SpacingScale.s20,
                SpacingScale.s16,
                SpacingScale.s40,
              ),
              child: Column(
                spacing: SpacingScale.s28,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [first, second],
              ),
            ),
          ),
          foot,
        ],
      );
    }
    return Row(
      spacing: SpacingScale.s28,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SpacingScale.s28,
              SpacingScale.s20,
              0,
              SpacingScale.s40,
            ),
            child: first,
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: SpacingScale.s12),
          child: SizedBox(
            width: 360,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      top: SpacingScale.s20,
                      bottom: SpacingScale.s40,
                    ),
                    child: second,
                  ),
                ),
                foot,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
