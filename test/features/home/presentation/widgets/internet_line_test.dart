import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/home/presentation/widgets/internet_line.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../../support/upload_progress.dart';

void main() {
  testWidgets('progress leaves the line alone, the internet still moves it', (
    tester,
  ) async {
    final sync = UploadingSync();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncNotifierProvider.overrideWith(() => sync),
          onWifiProvider.overrideWith((_) => Stream.value(true)),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: InternetLine(onOpen: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(await buildsOf<InternetLine>(tester, sync.advance), 0);

    sync.connect(false);
    await tester.pump();
    expect(find.text('3 waiting for internet'), findsOneWidget);

    sync.connect(true);
    await tester.pump();
    expect(find.text('3 waiting for internet'), findsNothing);
  });
}
