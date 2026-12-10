import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/wide_page_sides.dart';
import 'admin_tabs.dart';

const double adminWidePartGap = 22;

class AdminWidePage extends StatelessWidget {
  const AdminWidePage({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onTab,
    required this.onRefresh,
    required this.child,
  });

  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onTab;
  final RefreshCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      initialIndex: selected,
      child: Scaffold(
        body: RefreshIndicator.noSpinner(
          onRefresh: onRefresh,
          child: WidePageSides(
            builder: (context, start, end) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsetsDirectional.fromSTEB(
                start,
                MediaQuery.paddingOf(context).top + SpacingScale.s20,
                end,
                SpacingScale.s40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: adminWidePartGap,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SpacingScale.s4,
                    ),
                    child: Text(
                      AppLocalizations.of(context).admin_title,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ),
                  AdminTabs(tabs: tabs, onTab: onTab),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
