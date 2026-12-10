import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/recording/presentation/widgets/trim_waveform.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('in $name the chosen part\'s name reads on the card and its '
        'bars read on its field', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TrimWaveform(
              bars: List<double>.filled(64, 0.5),
              splitPoints: const [0.5],
              totalDuration: const Duration(minutes: 3),
              onSplitPointsChanged: (_) {},
              chosenPart: 1,
            ),
          ),
        ),
      );
      final colors = AppColors.of(tester.element(find.byType(TrimWaveform)));
      final field = tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byWidgetPredicate(
                (w) => w is PositionedDirectional && w.child is ColoredBox,
              ),
              matching: find.byType(ColoredBox),
            ),
          )
          .color;
      final bars = Color.alphaBlend(
        colors.foreground.withValues(alpha: 0.75),
        field,
      );
      final label = tester.widget<Text>(find.text('Part 2')).style!.color!;

      expect(_contrast(label, colors.card), greaterThanOrEqualTo(4.5));
      expect(_contrast(bars, field), greaterThanOrEqualTo(4.3));
    });
  }
}
