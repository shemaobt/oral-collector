import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/profile/presentation/widgets/send_group.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_switch.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/progress_beads.dart';

import '../../../../support/text_scale.dart';

final _lastSend = DateTime(2020, 3, 10);
const _last = 'Último envio 10 de mar.';

Future<void> _pump(
  WidgetTester tester,
  SyncState state, {
  VoidCallback? onSendNow,
  ValueChanged<bool>? onWifiOnlyChanged,
  double scale = 1,
  Locale locale = const Locale('pt'),
}) => pumpAtTextScale(
  tester,
  scale: scale,
  theme: AppTheme.lightTheme,
  locale: locale,
  child: SingleChildScrollView(
    child: SendGroup(
      syncState: state,
      onSendNow: onSendNow ?? () {},
      onWifiOnlyChanged: onWifiOnlyChanged ?? (_) {},
    ),
  ),
);

Finder get _sendNow => find.text('Enviar agora');

void main() {
  testWidgets('waiting with internet says so and «Enviar agora» sends', (
    tester,
  ) async {
    var sent = 0;
    await _pump(
      tester,
      SyncState(isOnline: true, pendingCount: 3, lastSentAt: _lastSend),
      onSendNow: () => sent++,
    );

    expect(find.text('Envio'), findsOneWidget);
    expect(find.text('3 esperando envio'), findsOneWidget);
    expect(find.text(_last), findsOneWidget);
    await tester.tap(_sendNow);
    expect(sent, 1);
  });

  testWidgets('with no internet the button is off and heard as unavailable', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var sent = 0;
    await _pump(
      tester,
      SyncState(pendingCount: 3, lastSentAt: _lastSend),
      onSendNow: () => sent++,
    );

    expect(find.text('3 esperando internet'), findsOneWidget);
    expect(find.text(_last), findsOneWidget);
    expect(
      tester.getSemantics(_sendNow),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    await tester.tap(_sendNow);
    expect(sent, 0);
    semantics.dispose();
  });

  testWidgets('while sending it counts, shows the share and the beads', (
    tester,
  ) async {
    await _pump(
      tester,
      SyncState(
        isOnline: true,
        pendingCount: 3,
        uploadingId: 'r1',
        syncProgress: 42,
        lastSentAt: _lastSend,
      ),
    );

    expect(find.text('Enviando 3 gravações'), findsOneWidget);
    expect(find.text('42%'), findsOneWidget);
    expect(
      tester.widget<ProgressBeads>(find.byType(ProgressBeads)).percent,
      42,
    );
    expect(_sendNow, findsNothing);
    expect(find.textContaining('Último envio'), findsNothing);
  });

  testWidgets('with nothing waiting it says all was sent', (tester) async {
    for (final closing in [null, 'r1']) {
      final state = SyncState(uploadingId: closing, lastSentAt: _lastSend);
      await _pump(tester, state);
      expect(find.text('Tudo enviado'), findsOneWidget);
      expect(find.text(_last), findsOneWidget);
      expect(_sendNow, findsNothing);
      expect(find.byType(ProgressBeads), findsNothing);
    }
  });

  testWidgets('with some stopped and none waiting it says how many', (
    tester,
  ) async {
    for (final (count, words) in [
      (1, '1 gravação não foi enviada'),
      (2, '2 gravações não foram enviadas'),
    ]) {
      await _pump(tester, SyncState(isOnline: true, stoppedCount: count));
      expect(find.text(words), findsOneWidget);
      expect(find.text('Tudo enviado'), findsNothing);
      expect(
        tester.widget<BrushSign>(find.byType(BrushSign).last).sign,
        Sign.info,
      );
      expect(_sendNow, findsNothing);
    }
  });

  testWidgets('with some waiting the stopped ones change nothing', (
    tester,
  ) async {
    await _pump(
      tester,
      const SyncState(isOnline: true, pendingCount: 3, stoppedCount: 2),
    );

    expect(find.text('3 esperando envio'), findsOneWidget);
    expect(find.textContaining('enviada'), findsNothing);
    expect(tester.widget<BrushSign>(find.byType(BrushSign).last).sign, Sign.up);
  });

  testWidgets('a send running in the browser reads as sending, with no '
      'button', (tester) async {
    for (final waiting in [0, 2]) {
      await _pump(
        tester,
        SyncState(
          isOnline: true,
          pendingCount: waiting,
          stoppedCount: 1,
          webSendingCount: 1,
        ),
      );

      expect(find.text('Enviando 1 gravação'), findsOneWidget);
      expect(find.text('Tudo enviado'), findsNothing);
      expect(find.byType(ProgressBeads), findsNothing);
      expect(_sendNow, findsNothing);
    }
  });

  testWidgets('every language shows the share and an older last upload', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      for (final uploading in ['r1', null]) {
        await _pump(
          tester,
          SyncState(
            pendingCount: 3,
            uploadingId: uploading,
            lastSentAt: _lastSend,
          ),
          locale: locale,
        );
        tester.takeException();
        expect(find.byType(ErrorWidget), findsNothing, reason: '$locale');
      }
    }
  });

  testWidgets('with no send known there is no «Último envio»', (tester) async {
    final state = SyncState(pendingCount: 1, lastSyncAt: _lastSend);
    await _pump(tester, state.copyWith(isOnline: true));

    expect(find.text('1 esperando envio'), findsOneWidget);
    expect(find.textContaining('Último envio'), findsNothing);
  });

  testWidgets('the Wi-Fi switch is heard with its name and turns off', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    bool? chosen;
    await _pump(
      tester,
      const SyncState(isOnline: true),
      onWifiOnlyChanged: (on) => chosen = on,
    );

    expect(
      tester.getSemantics(find.text('Enviar só no Wi-Fi')),
      isSemantics(
        label: 'Enviar só no Wi-Fi',
        isToggled: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(AppSwitch));
    expect(chosen, isFalse);
    chosen = null;
    await tester.tap(find.text('Enviar só no Wi-Fi'));
    expect(chosen, isFalse);
    semantics.dispose();
  });

  testWidgets('at 2x nothing overflows in any state', (tester) async {
    for (final state in [
      SyncState(isOnline: true, pendingCount: 3, lastSentAt: _lastSend),
      SyncState(pendingCount: 3, lastSentAt: _lastSend),
      const SyncState(isOnline: true, pendingCount: 3, uploadingId: 'r1'),
      const SyncState(isOnline: true, stoppedCount: 12),
    ]) {
      await _pump(tester, state, scale: 2);
      expectNoOverflow(tester);
    }
  });
}
