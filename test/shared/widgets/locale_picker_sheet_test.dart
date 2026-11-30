import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/l10n/supported_locales.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/locale_picker_sheet.dart';

void main() {
  Future<void> pumpApp(WidgetTester t, {required Widget home}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
  }

  testWidgets('each language name is exposed in its own language', (t) async {
    await pumpApp(t, home: const Scaffold(body: LocalePickerSheet()));

    for (final locale in supportedLocales) {
      final name = localeNativeNames[locale.languageCode]!;
      expect(
        t.getSemantics(find.bySemanticsLabel(name)).getSemanticsData().locale,
        locale,
        reason: name,
      );
    }
  });
}
