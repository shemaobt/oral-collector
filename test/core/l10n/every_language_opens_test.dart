import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/l10n/supported_locales.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/admin/presentation/widgets/admin_tabs.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:oral_collector/shared/widgets/app_shell.dart';

import '../../support/admin_data.dart';
import '../../support/router_app.dart';
import '../../support/text_scale.dart';

const _wide = Size(AppShell.wideBreakpoint + 200, 900);

void _speak(WidgetTester tester, Locale locale) {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

Future<void> _openIn(
  WidgetTester tester,
  String at, {
  Locale locale = const Locale('tpi'),
  Size size = kPhoneSize,
}) async {
  _speak(tester, locale);
  await pumpApp(
    tester,
    at: at,
    size: size,
    auth: PlatformAdmin.new,
    overrides: [adminRepositoryProvider.overrideWithValue(FakeAdminData())],
  );
}

void main() {
  for (final size in [kPhoneSize, _wide]) {
    testWidgets('in Tok Pisin Administração shows its tabs at ${size.width}', (
      tester,
    ) async {
      await _openIn(tester, '/admin', size: size);

      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: find.byType(AdminTabs), matching: find.byType(Tab)),
        findsWidgets,
      );
    });
  }

  for (final (at, page) in [
    ('/recordings', RecordingsListScreen),
    ('/recording/$recordingId/trim', TrimEditorScreen),
  ]) {
    testWidgets('in Tok Pisin $at opens', (tester) async {
      await _openIn(tester, at);

      expect(tester.takeException(), isNull);
      expect(find.byType(page), findsOneWidget);
    });
  }

  for (final (kind, size) in [('sheet', kPhoneSize), ('window', _wide)]) {
    testWidgets('in Tok Pisin a $kind opens', (tester) async {
      await _openIn(tester, '/recordings', size: size);

      unawaited(
        showAppSheet<void>(
          context: tester.element(find.byType(RecordingsListScreen)),
          builder: (_) => const Text('inside'),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('inside'), findsOneWidget);
    });
  }

  for (final locale in supportedLocales) {
    testWidgets('${locale.languageCode} has Material and Cupertino words', (
      tester,
    ) async {
      await _openIn(tester, '/recordings', locale: locale);

      final context = tester.element(find.byType(RecordingsListScreen));
      expect(Localizations.localeOf(context), locale);
      expect(MaterialLocalizations.of(context).okButtonLabel, isNotEmpty);
      expect(CupertinoLocalizations.of(context).copyButtonLabel, isNotEmpty);
    });
  }

  for (final (code, back) in [
    ('en', 'Back'),
    ('pt', 'Voltar'),
    ('tpi', 'Back'),
  ]) {
    testWidgets('$code reads the back button as $back', (tester) async {
      await _openIn(tester, '/recordings', locale: Locale(code));

      final context = tester.element(find.byType(RecordingsListScreen));
      expect(MaterialLocalizations.of(context).backButtonTooltip, back);
    });
  }
}
