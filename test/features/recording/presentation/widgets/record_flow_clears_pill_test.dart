/// ENG-3036: the record flow runs inside the shell, so its last control has
/// to end above the floating pill even when a three-button bar lifts it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/widgets/register_selection_step.dart';
import 'package:oral_collector/shared/widgets/app_shell/floating_nav_bar.dart';

import '../../../../support/text_scale.dart';

void main() {
  testWidgets('with three buttons the Continue button ends above the pill', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await pumpAtTextScale(
        tester,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              viewPadding: const EdgeInsets.only(bottom: 48),
              systemGestureInsets: EdgeInsets.zero,
            ),
            child: RegisterSelectionStep(
              selectedRegisterId: 'r',
              onSelect: (_) {},
              onNext: () {},
            ),
          ),
        ),
      );

      final screen =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final pillTop = screen - FloatingNavBar.height - 72;
      expect(
        tester.getBottomLeft(find.byType(ElevatedButton)).dy,
        lessThanOrEqualTo(pillTop),
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
