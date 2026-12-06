import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/app_link.dart';
import 'package:oral_collector/shared/widgets/section_header.dart';

void main() {
  testWidgets(
    'on desktop, a link and its section header stay 44 high',
    variant: TargetPlatformVariant.desktop(),
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Column(
              children: [
                SectionHeader(
                  title: 'Parts',
                  trailing: AppLink(
                    label: 'Join all again',
                    onPressed: () {},
                    flush: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(AppLink)).height, 44);
      expect(tester.getSize(find.byType(SectionHeader)).height, 44);
    },
  );
}
