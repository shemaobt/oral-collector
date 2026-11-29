import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_password_field.dart';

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
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const LoginScreen(),
      ),
    ),
  );
  await tester.pump();
  return lookupAppLocalizations(locale);
}

final _password = find.descendant(
  of: find.byType(AppPasswordField),
  matching: find.byType(EditableText),
);

Future<void> _openKeyboardOnPassword(
  WidgetTester tester,
  double keyboard,
) async {
  await tester.tap(_password);
  await tester.pump();
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  await tester.pumpAndSettle();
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

  testWidgets(
    'with the keyboard open on the password, the field and the sign-in '
    'button stay above it and the photo stays put',
    (tester) async {
      const keyboard = 336.0;
      const height = 844.0;
      final l10n = await _pumpSignIn(tester, size: const Size(390, height));
      final photo = find.image(const AssetImage('assets/hero_login.jpg'));
      final photoTop = tester.getTopLeft(photo).dy;

      await _openKeyboardOnPassword(tester, keyboard);

      const visibleBottom = height - keyboard;
      expect(
        tester.getBottomLeft(_password).dy,
        lessThanOrEqualTo(visibleBottom),
      );
      expect(
        tester.getBottomLeft(find.text(l10n.auth_signIn)).dy,
        lessThanOrEqualTo(visibleBottom),
      );
      expect(tester.getTopLeft(photo).dy, photoTop);
    },
  );

  testWidgets(
    'on a short landscape phone with the keyboard open, scrolling brings the '
    'sign-in button into view',
    (tester) async {
      const keyboard = 162.0;
      const height = 320.0;
      final l10n = await _pumpSignIn(
        tester,
        size: const Size(568, height),
        padding: const FakeViewPadding(left: 47, right: 47, bottom: 21),
      );
      await _openKeyboardOnPassword(tester, keyboard);
      final signIn = find.text(l10n.auth_signIn);

      final sheet = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first;
      await tester.drag(sheet, const Offset(0, 1000));
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(signIn).dy, greaterThan(height - keyboard));

      for (var i = 0; i < 10; i++) {
        if (tester.getBottomLeft(signIn).dy <= height - keyboard) break;
        await tester.drag(sheet, const Offset(0, -60));
        await tester.pumpAndSettle();
      }

      expect(tester.getTopLeft(signIn).dy, greaterThanOrEqualTo(0));
      expect(
        tester.getBottomLeft(signIn).dy,
        lessThanOrEqualTo(height - keyboard),
      );
    },
  );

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
          final text = l10n.auth_welcomeBack;
          final paragraph = tester.renderObject<RenderParagraph>(title);
          final glyphs = paragraph.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length),
          );
          for (final glyph in glyphs) {
            expect(glyph.left, greaterThanOrEqualTo(0));
            expect(glyph.right, lessThanOrEqualTo(paragraph.size.width));
          }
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
