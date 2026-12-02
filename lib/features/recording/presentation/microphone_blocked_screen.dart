import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/round_button.dart';

final openAppSettingsProvider = Provider<Future<void> Function()>(
  (_) => AppSettings.openAppSettings,
);

final microphoneAllowedProvider = Provider<Future<bool> Function()>(
  (_) => () async {
    final recorder = AudioRecorder();
    try {
      return await recorder.hasPermission(request: false);
    } finally {
      await recorder.dispose();
    }
  },
);

class MicrophoneBlockedScreen extends ConsumerStatefulWidget {
  const MicrophoneBlockedScreen({super.key});

  @override
  ConsumerState<MicrophoneBlockedScreen> createState() =>
      _MicrophoneBlockedScreenState();
}

class _MicrophoneBlockedScreenState
    extends ConsumerState<MicrophoneBlockedScreen>
    with WidgetsBindingObserver {
  static const _rowHeight = 48.0;
  static const _edge = 20.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_closeIfAllowed());
  }

  Future<void> _closeIfAllowed() async {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final allowed = await ref.read(microphoneAllowedProvider)();
    if (allowed && mounted && ModalRoute.of(context)?.isCurrent == true) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: _rowHeight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: _edge),
                  child: RoundButton.sign(
                    sign: Sign.plus,
                    size: RoundButtonSize.small,
                    turns: 0.125,
                    tone: RoundButtonTone.resting,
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
