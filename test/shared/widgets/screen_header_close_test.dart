import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/screen_header.dart';

void main() {
  testWidgets('the close disc sits at the end, above the title, and closes', (
    tester,
  ) async {
    var closed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          appBar: ScreenHeader(
            title: 'New storyteller',
            onClose: () => closed++,
          ),
        ),
      ),
    );
    final disc = find.bySemanticsLabel('Close');
    final width = tester.getSize(find.byType(Scaffold)).width;

    expect(tester.getRect(disc).right, closeTo(width - 18, 0.1));
    expect(
      tester.getRect(disc).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('New storyteller')).top),
    );

    await tester.tap(disc);
    expect(closed, 1);
  });
}
