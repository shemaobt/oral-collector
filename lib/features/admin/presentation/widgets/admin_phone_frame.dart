import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/screen_header.dart';

const double _partGap = 18;
const double _tabGap = 26;

class AdminPhoneFrame extends StatelessWidget {
  const AdminPhoneFrame({
    super.key,
    required this.tabs,
    required this.onTab,
    required this.onRefresh,
    required this.child,
  });

  final List<String> tabs;
  final ValueChanged<int> onTab;
  final RefreshCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: ScreenHeader(
          title: AppLocalizations.of(context).admin_title,
          onBack: () => popOrGo(context, '/profile'),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpacingScale.s16,
                _partGap,
                SpacingScale.s16,
                0,
              ),
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: EdgeInsets.zero,
                labelPadding: const EdgeInsetsDirectional.only(end: _tabGap),
                onTap: onTab,
                tabs: [for (final label in tabs) Tab(text: label)],
              ),
            ),
            Expanded(
              child: RefreshIndicator.noSpinner(
                onRefresh: onRefresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    SpacingScale.s16,
                    _partGap,
                    SpacingScale.s16,
                    SpacingScale.s40,
                  ),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
