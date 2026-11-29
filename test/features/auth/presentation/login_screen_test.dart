import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

class _NoSession extends AuthNotifier {
  @override
  Future<void> restoreSession() async {}
}

Future<AppLocalizations> _pumpSignIn(
  WidgetTester tester, {
  required Size size,
  FakeViewPadding padding = const FakeViewPadding(top: 47, bottom: 34),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = padding;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authNotifierProvider.overrideWith(_NoSession.new)],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const LoginScreen(),
      ),
    ),
  );
  return lookupAppLocalizations(locale);
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(rootBundle.load('assets/fonts/$file'));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('Geist', ['Geist-Medium.ttf', 'Geist-SemiBold.ttf']);
    await _loadFont('CaveatBrush', ['CaveatBrush-Regular.ttf']);
  });

  for (final width in const [390.0, 320.0]) {
    for (final code in const ['pt', 'id', 'es', 'fr']) {
      testWidgets(
        'in $code at $width wide the title fits the sheet and is the one '
        'top heading',
        (tester) async {
          final l10n = await _pumpSignIn(
            tester,
            size: Size(width, 844),
            locale: Locale(code),
          );
          final title = find.text(l10n.auth_welcomeBack);

          expect(tester.takeException(), isNull);
          final paragraph = tester.renderObject<RenderParagraph>(title);
          final glyphs = paragraph.getBoxesForSelection(
            TextSelection(
              baseOffset: 0,
              extentOffset: l10n.auth_welcomeBack.length,
            ),
          );
          expect(
            glyphs.map((glyph) => glyph.right),
            everyElement(lessThanOrEqualTo(paragraph.size.width)),
          );
          expect(
            find.semantics.byPredicate(
              (node) => node.getSemanticsData().headingLevel == 1,
            ),
            findsOne,
          );
          expect(tester.getSemantics(title).getSemanticsData().headingLevel, 1);
        },
      );
    }
  }
}
