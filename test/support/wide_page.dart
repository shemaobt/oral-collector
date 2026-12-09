import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_shell/web_sidebar.dart';

const wideFrame = [(1280.0, 276.0, 1268.0), (1920.0, 542.0, 1642.0)];

void wideWindow(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

class BesideMenu extends StatelessWidget {
  const BesideMenu({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox(width: WebSidebar.width + WebSidebar.margin),
      Expanded(child: child),
    ],
  );
}
