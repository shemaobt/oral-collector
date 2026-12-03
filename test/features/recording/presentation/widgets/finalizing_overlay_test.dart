import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/finalizing_overlay.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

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
  const sentences = {
    FinalizationErrorKind.noAudio: 'No audio came back from the recorder.',
    FinalizationErrorKind.downloadFailed:
        'The audio was recorded but could not be read back.',
    FinalizationErrorKind.storageUnavailable:
        'Something went wrong. Please try again later.',
    FinalizationErrorKind.captureInterrupted:
        'Recording stopped before you pressed stop, so no audio was kept.',
  };

  for (final MapEntry(key: kind, value: sentence) in sentences.entries) {
    testWidgets('${kind.name} says what happened', (tester) async {
      await _pump(tester, kind);

      expect(find.text("Couldn't save this recording"), findsOneWidget);
      expect(find.text(sentence), findsOneWidget);
    });
  }

  testWidgets('no audio kept: «Record again» dismisses', (tester) async {
    var tapped = 0;
    await _pump(
      tester,
      FinalizationErrorKind.noSegments,
      onDiscard: () => tapped++,
    );

    expect(find.text('No audio was kept.'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
    await tester.tap(find.text('Record again'));

    expect(tapped, 1);
  });

  testWidgets('«Back» dismisses, claiming to discard nothing', (tester) async {
    var tapped = 0;
    await _pump(
      tester,
      FinalizationErrorKind.captureInterrupted,
      onDiscard: () => tapped++,
    );

    await tester.tap(find.text('Back'));
    await tester.pump();

    expect(tapped, 1);
  });
}
