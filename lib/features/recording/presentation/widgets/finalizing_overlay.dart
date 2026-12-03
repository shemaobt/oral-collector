// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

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
      FinalizationErrorKind.noSegments => Semantics(
        liveRegion: true,
        child: _NothingKept(onRecordAgain: onDiscard),
      ),
      FinalizationErrorKind.noAudio => _browserFailure(
        context,
        l10n.recording_finalizationFailedBodyNoAudio,
      ),
      FinalizationErrorKind.downloadFailed => _browserFailure(
        context,
        l10n.recording_finalizationFailedBodyDownload,
      ),
      // Deliberately the generic line: every specific body here would be false
      // for a refused write — the read worked, and nothing was kept anywhere.
      // Generic and true beats specific and wrong (ENG-408, ENG-421).
      FinalizationErrorKind.storageUnavailable => _browserFailure(
        context,
        l10n.error_generic,
      ),
      FinalizationErrorKind.captureInterrupted => _browserFailure(
        context,
        l10n.recording_finalizationFailedBodyCaptureInterrupted,
      ),
    };
  }

  Widget _browserFailure(BuildContext context, String body) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      container: true,
      liveRegion: true,
      label: '${l10n.recording_finalizationFailed}. $body',
      child: SizedBox.expand(
        child: ColoredBox(
          color: colors.background,
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SpacingScale.s32,
                ),
                child: _ErrorContent(
                  colors: colors,
                  theme: theme,
                  l10n: l10n,
                  body: body,
                  onDiscard: onDiscard,
                ),
              ),
            ),
          ),
        ),
      ),
    );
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

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({
    required this.colors,
    required this.theme,
    required this.l10n,
    required this.body,
    required this.onDiscard,
  });

  final AppColorSet colors;
  final ThemeData theme;
  final AppLocalizations l10n;
  final String body;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.alertTriangle, size: 40, color: colors.accent),
        const SizedBox(height: SpacingScale.s16),
        Text(
          l10n.recording_finalizationFailed,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: SpacingScale.s8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.secondary),
        ),
        const SizedBox(height: SpacingScale.s24),
        FilledButton.tonal(
          onPressed: onDiscard,
          // Dismissing clears the error and nothing else — no audio is thrown
          // away here, so the button must not say it is.
          child: Text(l10n.recording_finalizationErrorBack),
        ),
      ],
    );
  }
}
