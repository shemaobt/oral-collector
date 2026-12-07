import 'package:flutter/material.dart';

const double _tabGap = 26;

class AdminTabs extends StatelessWidget {
  const AdminTabs({super.key, required this.tabs, required this.onTab});

  final List<String> tabs;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) => TabBar(
    isScrollable: true,
    tabAlignment: TabAlignment.start,
    padding: EdgeInsets.zero,
    labelPadding: const EdgeInsetsDirectional.only(end: _tabGap),
    onTap: onTab,
    tabs: [for (final label in tabs) Tab(text: label)],
  );
}
