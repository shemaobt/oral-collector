import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/sync_now.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../support/notice_fill.dart';

class _BlockedSyncNotifier extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true, pendingCount: 2);

  @override
  Future<void> syncAll() async {
    state = state.copyWith(blockReason: SyncBlockReason.wifiOnly);
  }
}

class _RunningSyncNotifier extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true, pendingCount: 2);

  @override
  Future<void> syncAll() async {
    state = state.copyWith(lastSyncAt: DateTime(2026), pendingCount: 0);
  }
}

Widget _harnessWith(Override override) {
  return ProviderScope(
    overrides: [override],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => syncNowWithFeedback(context, ref),
            child: const Text('sync'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  final AppLocalizations l10n = AppLocalizationsEn();

  Future<void> tapSync(WidgetTester tester) async {
    await tester.tap(find.text('sync'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a queue held back by Wi-Fi-only says so', (tester) async {
    await tester.pumpWidget(
      _harnessWith(syncNotifierProvider.overrideWith(_BlockedSyncNotifier.new)),
    );
    await tester.pumpAndSettle();

    await tapSync(tester);

    expect(find.text(l10n.sync_waitingForWifi), findsOneWidget);
    expect(
      noticeFill(tester, l10n.sync_waitingForWifi),
      AppColors.light.primary,
    );
    expect(
      find.byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.info),
      findsOneWidget,
    );
  });

  testWidgets('a queue that runs says nothing', (tester) async {
    await tester.pumpWidget(
      _harnessWith(syncNotifierProvider.overrideWith(_RunningSyncNotifier.new)),
    );
    await tester.pumpAndSettle();

    await tapSync(tester);

    expect(find.text(l10n.sync_waitingForWifi), findsNothing);
  });
}
