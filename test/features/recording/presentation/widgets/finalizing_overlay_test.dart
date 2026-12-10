import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/finalizing_overlay.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_tile.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

Future<void> _pump(
  WidgetTester tester,
  FinalizationErrorKind kind, {
  VoidCallback? onDiscard,
}) => tester.pumpWidget(
  _wrap(
    FinalizingOverlay(
      errorKind: kind,
      onDiscard: onDiscard ?? () {},
      onSeeKept: () {},
    ),
  ),
);

void main() {
  const browserKinds = [
    FinalizationErrorKind.noAudio,
    FinalizationErrorKind.downloadFailed,
    FinalizationErrorKind.storageUnavailable,
    FinalizationErrorKind.captureInterrupted,
  ];

  for (final kind in [FinalizationErrorKind.noSegments, ...browserKinds]) {
    testWidgets('${kind.name}: no audio kept, «Record again» calls back', (
      tester,
    ) async {
      var tapped = 0;
      await _pump(tester, kind, onDiscard: () => tapped++);

      expect(find.text('No audio was kept.'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('No audio was kept.')),
        isSemantics(isLiveRegion: true, label: 'No audio was kept.'),
      );
      expect(find.text('Back'), findsNothing);
      await tester.tap(find.text('Record again'));

      expect(tapped, 1);
    });
  }

  for (final (window, card) in const [(1280.0, 334.0), (320.0, 288.0)]) {
    testWidgets('in a window $window wide the card is $card wide', (
      tester,
    ) async {
      tester.view.physicalSize = Size(window, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pump(tester, FinalizationErrorKind.captureInterrupted);

      expect(tester.getSize(find.byType(AppTile)).width, card);
    });
  }
}
