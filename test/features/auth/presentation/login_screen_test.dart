import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/features/auth/presentation/widgets/entrance_fields.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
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
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const LoginScreen(),
      ),
    ),
  );
  return lookupAppLocalizations(locale);
}

final _password = find.descendant(
  of: find.byType(AppPasswordField),
  matching: find.byType(EditableText),
);

Future<void> _focusPassword(WidgetTester tester, double keyboard) async {
  await tester.ensureVisible(_password);
  await tester.pumpAndSettle();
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

  for (final (typed, passwordErrors) in const [('x', 1), ('longenough', 0)]) {
    testWidgets(
      'with the keyboard open on the password, the field and the whole sign-in '
      'button stay above it, typed into or refused with $passwordErrors '
      'password errors, and the photo stays put',
      (tester) async {
        const keyboard = 336.0;
        const height = 844.0;
        const visibleBottom = height - keyboard;
        final l10n = await _pumpSignIn(tester, size: const Size(390, height));
        final photo = find.image(const AssetImage('assets/hero_login.jpg'));
        final photoTop = tester.getTopLeft(photo).dy;
        final signIn = find.widgetWithText(AppButton, l10n.auth_signIn);

        void expectClear() {
          expect(
            tester.getBottomLeft(_password).dy,
            lessThanOrEqualTo(visibleBottom),
          );
          expect(
            tester.getBottomLeft(signIn).dy,
            lessThanOrEqualTo(visibleBottom),
          );
          expect(tester.getTopLeft(photo).dy, photoTop);
        }

        await _focusPassword(tester, keyboard);
        expectClear();

        await tester.enterText(_password, typed);
        await tester.pumpAndSettle();
        expectClear();

        await tester.tap(signIn);
        await tester.pumpAndSettle();
        expect(find.text(l10n.auth_emailRequired), findsOne);
        expect(
          find.text(l10n.auth_passwordTooShort),
          findsExactly(passwordErrors),
        );
        expectClear();
      },
    );
  }

  testWidgets(
    'with the password focused, the forgot-password link and the sign-in '
    'button stay their own screen-reader nodes',
    (tester) async {
      final l10n = await _pumpSignIn(tester, size: const Size(390, 844));
      await _focusPassword(tester, 336);

      for (final label in [l10n.auth_forgotPassword, l10n.auth_signIn]) {
        final enclosing = <SemanticsData>[];
        for (
          var node = tester.getSemantics(find.text(label)).parent;
          node != null;
          node = node.parent
        ) {
          enclosing.add(node.getSemanticsData());
        }
        expect(
          enclosing.where((node) => node.flagsCollection.isTextField),
          isEmpty,
        );
      }
    },
  );

  testWidgets(
    'on a short landscape phone with the keyboard open, the password stays '
    'below the status bar and scrolling brings the sign-in button into view',
    (tester) async {
      const keyboard = 162.0;
      const height = 320.0;
      const statusBar = 24.0;
      const visible = height - keyboard;
      final l10n = await _pumpSignIn(
        tester,
        size: const Size(568, height),
        padding: const FakeViewPadding(top: statusBar, bottom: 21),
      );
      await _focusPassword(tester, keyboard);
      final signIn = find.widgetWithText(AppButton, l10n.auth_signIn);

      expect(
        tester.getTopLeft(find.byType(EntrancePasswordField)).dy,
        greaterThanOrEqualTo(statusBar),
      );
      expect(tester.getBottomLeft(_password).dy, lessThanOrEqualTo(visible));
      expect(tester.getBottomLeft(signIn).dy, greaterThan(visible));

      await tester.drag(_password, const Offset(0, -100));
      await tester.pumpAndSettle();

      expect(tester.getBottomLeft(signIn).dy, lessThanOrEqualTo(visible));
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
