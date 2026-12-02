import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/round_button.dart';

final openAppSettingsProvider = Provider<Future<void> Function()>(
  (_) => AppSettings.openAppSettings,
);

class MicrophoneBlockedScreen extends ConsumerWidget {
  const MicrophoneBlockedScreen({super.key});

  static const _rowHeight = 48.0;
  static const _edge = 20.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: _rowHeight,
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: _edge),
                  child: RoundButton.sign(
                    sign: Sign.plus,
                    size: RoundButtonSize.small,
                    turns: 0.125,
                    tone: RoundButtonTone.onCard,
                    semanticLabel: l10n.common_close,
                    onPressed: () => context.go('/home'),
                  ),
                ),
              ),
            ),
            Expanded(
              child: EmptyState.sign(
                sign: Sign.micOff,
                tone: EmptyTone.failed,
                title: l10n.recording_micBlockedTitle,
                description: l10n.recording_micBlockedBody,
                action: AppButton(
                  label: l10n.recording_micBlockedOpenSettings,
                  size: HandCutButtonSize.small,
                  onPressed: () => ref.read(openAppSettingsProvider)(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
