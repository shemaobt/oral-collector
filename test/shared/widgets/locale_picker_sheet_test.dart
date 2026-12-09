import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/l10n/locale_provider.dart';
import 'package:oral_collector/core/l10n/supported_locales.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:oral_collector/shared/widgets/locale_picker_sheet.dart';

void main() {
  Future<void> pumpApp(
    WidgetTester t, {
    required Widget home,
    Locale? appLocale,
    Locale? phone,
    Size size = const Size(390, 844),
    double statusBar = 0,
  }) async {
    t.view.physicalSize = size;
    t.platformDispatcher.localesTestValue = [?phone];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    t.view.padding = FakeViewPadding(top: statusBar);
    t.view.viewPadding = FakeViewPadding(top: statusBar);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: appLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: supportedLocales,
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

  bool marked(WidgetTester t, String name) => isSemantics(
    isSelected: true,
  ).matches(t.getSemantics(find.bySemanticsLabel(name)), {});

  testWidgets('marks the language the app shows when none was chosen', (
    t,
  ) async {
    await pumpApp(
      t,
      home: const Scaffold(body: LocalePickerSheet()),
      phone: const Locale('pt'),
    );

    expect(marked(t, 'Português'), isTrue);
    expect(marked(t, 'English'), isFalse);
  });

  testWidgets('marks English when the phone speaks a language the app lacks', (
    t,
  ) async {
    await pumpApp(
      t,
      home: const Scaffold(body: LocalePickerSheet()),
      phone: const Locale('xx'),
    );

    expect(marked(t, 'English'), isTrue);
  });

  testWidgets('marks the language chosen before', (t) async {
    await pumpApp(
      t,
      home: const Scaffold(body: LocalePickerSheet()),
      phone: const Locale('pt'),
      appLocale: const Locale('es'),
    );
    final container = ProviderScope.containerOf(
      t.element(find.byType(LocalePickerSheet)),
    );
    container.read(localeProvider.notifier).state = const Locale('es');
    await t.pump();

    expect(marked(t, 'Español'), isTrue);
    expect(marked(t, 'Português'), isFalse);
  });

  testWidgets('opens below the status bar and scrolls to the last language', (
    t,
  ) async {
    await pumpApp(
      t,
      size: const Size(360, 640),
      statusBar: 24,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showAppSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            scrollable: false,
            builder: (_) => const LocalePickerSheet(),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();

    expect(
      t.getTopLeft(find.byType(LocalePickerSheet)).dy,
      greaterThanOrEqualTo(24),
    );
    final last = localeNativeNames[supportedLocales.last.languageCode]!;
    await t.scrollUntilVisible(find.text(last), 100);
    expect(find.text(last), findsOneWidget);
  });
}
