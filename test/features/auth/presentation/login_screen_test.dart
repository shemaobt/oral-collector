import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/app_password_field.dart';

class _NoSession extends AuthNotifier {
  @override
  Future<void> restoreSession() async {}
}

void main() {
  testWidgets(
    'with the keyboard open on the password, the field and the sign-in '
    'button stay above it and the photo stays put',
    (tester) async {
      const keyboard = 336.0;
      const height = 844.0;
      tester.view.physicalSize = const Size(390, height);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);
      final en = AppLocalizationsEn();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authNotifierProvider.overrideWith(_NoSession.new)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('en'),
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
      final password = find.descendant(
        of: find.byType(AppPasswordField),
        matching: find.byType(EditableText),
      );
      final photo = find.image(const AssetImage('assets/hero_login.jpg'));
      final photoTop = tester.getTopLeft(photo).dy;

      await tester.tap(password);
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      const visibleBottom = height - keyboard;
      expect(
        tester.getBottomLeft(password).dy,
        lessThanOrEqualTo(visibleBottom),
      );
      expect(
        tester.getBottomLeft(find.text(en.auth_signIn)).dy,
        lessThanOrEqualTo(visibleBottom),
      );
      expect(tester.getTopLeft(photo).dy, photoTop);
    },
  );
}
