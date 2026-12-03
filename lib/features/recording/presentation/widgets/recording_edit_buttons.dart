import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/brush_sign.dart';

class RecordingEditButtons extends StatelessWidget {
  const RecordingEditButtons({
    super.key,
    required this.onEditAudio,
    required this.onEditDetails,
  });

  final VoidCallback? onEditAudio;
  final VoidCallback? onEditDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SpacingScale.s12,
        children: [
          Expanded(
            child: AppButton(
              label: l10n.recording_editAudio,
              sign: Sign.scissors,
              tone: HandCutButtonTone.quiet,
              size: HandCutButtonSize.small,
              onPressed: onEditAudio,
            ),
          ),
          Expanded(
            child: AppButton(
              label: l10n.recording_editDetails,
              sign: Sign.pencil,
              tone: HandCutButtonTone.quiet,
              size: HandCutButtonSize.small,
              onPressed: onEditDetails,
            ),
          ),
        ],
      ),
    );
  }
}
