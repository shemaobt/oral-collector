import 'package:flutter/material.dart';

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
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
              child: Column(
                spacing: 28,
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
      spacing: 28,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(28, 20, 0, 40),
            child: first,
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: SizedBox(
            width: 360,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 20, bottom: 40),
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
