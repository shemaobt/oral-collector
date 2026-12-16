import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/l10n/localizations_delegates.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/app_version/app_version_providers.dart';
import 'package:oral_collector/features/app_version/data/store_listing.dart';
import 'package:oral_collector/features/app_version/presentation/update_notice.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

const _title = 'There is a new version';

Future<List<Uri>> _open(WidgetTester tester) async {
  final opened = <Uri>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        openStoreListingProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showUpdateNotice(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return opened;
}

void main() {
  testWidgets('says the new version is in the store', (tester) async {
    await _open(tester);

    expect(find.text(_title), findsOneWidget);
    expect(
      find.text('It is already in the store. Your recordings stay here.'),
      findsOneWidget,
    );
  });

  testWidgets('«Update» opens the app\'s own store listing', (tester) async {
    final opened = await _open(tester);

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    expect(opened, [storeListingUri(defaultTargetPlatform)]);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('«Not now» closes it and opens nothing', (tester) async {
    final opened = await _open(tester);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(find.text(_title), findsNothing);
  });
}
