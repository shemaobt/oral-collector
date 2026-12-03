// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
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
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    if (errorKind == FinalizationErrorKind.finalizationFailed) {
      return Semantics(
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
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label:
          '${l10n.recording_finalizationFailed}. '
          '${_errorBody(l10n, errorKind)}',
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
                  errorKind: errorKind,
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

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({
    required this.colors,
    required this.theme,
    required this.l10n,
    required this.errorKind,
    required this.onDiscard,
  });

  final AppColorSet colors;
  final ThemeData theme;
  final AppLocalizations l10n;
  final FinalizationErrorKind errorKind;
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
          _errorBody(l10n, errorKind),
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

String _errorBody(AppLocalizations l10n, FinalizationErrorKind kind) {
  switch (kind) {
    case FinalizationErrorKind.noAudio:
      return l10n.recording_finalizationFailedBodyNoAudio;
    case FinalizationErrorKind.downloadFailed:
      return l10n.recording_finalizationFailedBodyDownload;
    // Deliberately the generic line: every specific body here would be false
    // for a refused write — the read worked, and nothing was kept anywhere.
    // Generic and true beats specific and wrong (ENG-408, ENG-421).
    case FinalizationErrorKind.storageUnavailable:
      return l10n.error_generic;
    case FinalizationErrorKind.captureInterrupted:
      return l10n.recording_finalizationFailedBodyCaptureInterrupted;
    case FinalizationErrorKind.finalizationFailed:
    case FinalizationErrorKind.noSegments:
      return l10n.recording_finalizationFailedBody;
  }
}
