import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/tokens.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_overlay.dart';
import 'package:oral_collector/features/recording/presentation/widgets/complete_ficha_pill.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../../support/text_scale.dart';

/// A tablet/desktop viewport: the detail screen switches layouts at 700.
const _wideSize = Size(800, 600);

/// What an iPhone reserves at the bottom for the home indicator.
const _homeIndicator = 34.0;

Future<void> _pumpWide(WidgetTester tester) => pumpAtTextScale(
  tester,
  size: _wideSize,
  child: SizedBox.expand(
    child: Stack(
      children: [CompleteFichaOverlay(pendencyCount: 3, onTap: () {})],
    ),
  ),
);

/// A phone with a home indicator, pumped through a real Scaffold so the test
/// also proves the padding survives the trip down to the overlay. Returns the
/// body's context, which is the one the detail screen reads its reserve from.
Future<BuildContext> _pumpWithHomeIndicator(WidgetTester tester) async {
  tester.view.physicalSize = kPhoneSize * 3.0;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  BuildContext? captured;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(bottom: _homeIndicator),
              viewPadding: const EdgeInsets.only(bottom: _homeIndicator),
            ),
            child: Scaffold(
              body: Stack(
                children: [
                  Builder(
                    builder: (bodyContext) {
                      captured = bodyContext;
                      return const SizedBox.expand();
                    },
                  ),
                  CompleteFichaOverlay(pendencyCount: 3, onTap: () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return captured!;
}

void main() {
  testWidgets(
    'the pill keeps the phone gap above the bottom on a wide screen',
    (tester) async {
      await _pumpWide(tester);

      final pill = tester.getRect(find.byType(CompleteFichaPill));

      expect(pill.bottom, closeTo(_wideSize.height - SpacingScale.s28, 0.01));
    },
  );

  testWidgets('the pill stays out of the system gesture area', (tester) async {
    await _pumpWithHomeIndicator(tester);

    final pill = tester.getRect(find.byType(CompleteFichaPill));

    expect(
      pill.bottom,
      lessThanOrEqualTo(kPhoneSize.height - _homeIndicator),
      reason: 'the pill reaches into the home indicator gesture zone',
    );
  });

  testWidgets('the pill keeps its own gap above the gesture area', (
    tester,
  ) async {
    await _pumpWithHomeIndicator(tester);

    final pill = tester.getRect(find.byType(CompleteFichaPill));

    // Not merely outside the gesture zone: the designed offset is measured from
    // the top of it, not from the physical bottom of the screen.
    expect(
      pill.bottom,
      closeTo(kPhoneSize.height - _homeIndicator - SpacingScale.s28, 0.01),
    );
  });

  testWidgets('the scroll reserve covers everything the pill occupies', (
    tester,
  ) async {
    final context = await _pumpWithHomeIndicator(tester);

    final pill = tester.getRect(find.byType(CompleteFichaPill));

    // The phone layout leaves this much room at the end of its scrollable. It
    // has to account for the gesture area too, or the pill still lands on the
    // last card of a fully scrolled page.
    expect(
      CompleteFichaOverlay.scrollReserve(context),
      greaterThanOrEqualTo(kPhoneSize.height - pill.top),
    );
  });
}
