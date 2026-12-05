import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../notifiers/recording_session_state.dart';

class FinalizingOverlay extends StatelessWidget {
  const FinalizingOverlay({
    super.key,
    required this.errorKind,
    required this.onDiscard,
    required this.onSeeKept,
  });

  final FinalizationErrorKind errorKind;
  final VoidCallback onDiscard;
  final VoidCallback onSeeKept;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return switch (errorKind) {
      FinalizationErrorKind.finalizationFailed => Semantics(
        liveRegion: true,
        child: EmptyState.sign(
          sign: Sign.info,
          tone: EmptyTone.failed,
          title: l10n.recording_notSavedTitle,
          description: l10n.recording_notSavedKept,
          action: AppButton(
            label: l10n.recording_seeKept,
            onPressed: onSeeKept,
          ),
          padding: const EdgeInsets.fromLTRB(26, 0, 26, 60),
        ),
      ),
      FinalizationErrorKind.noSegments ||
      FinalizationErrorKind.noAudio ||
      FinalizationErrorKind.downloadFailed ||
      FinalizationErrorKind.storageUnavailable ||
      FinalizationErrorKind.captureInterrupted => Semantics(
        liveRegion: true,
        child: _NothingKept(onRecordAgain: onDiscard),
      ),
    };
  }
}

class _NothingKept extends StatelessWidget {
  const _NothingKept({required this.onRecordAgain});

  final VoidCallback onRecordAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(SpacingScale.s16),
        child: SizedBox(
          width: double.infinity,
          child: AppTile(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
            child: Column(
              spacing: 14,
              children: [
                const AppDisc(
                  size: DiscSize.notice,
                  tone: DiscTone.failed,
                  child: BrushSign(Sign.info),
                ),
                Text(
                  l10n.recording_nothingKept,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontSize: 17),
                ),
                AppButton(
                  label: l10n.recording_recordAnew,
                  sign: Sign.mic,
                  tone: HandCutButtonTone.quietOnCard,
                  size: HandCutButtonSize.small,
                  onPressed: onRecordAgain,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
