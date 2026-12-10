// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_question.dart';

Future<bool> showLeaveRecordingDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final colors = AppColors.of(context);
  final discard = await showAppQuestion<bool>(
    context: context,
    title: l10n.recording_discardTitle,
    message: l10n.recording_discardMessage,
    actionsBuilder: (ctx) => [
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(),
        child: Text(l10n.common_cancel),
      ),
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(true),
        style: TextButton.styleFrom(foregroundColor: colors.error),
        child: Text(l10n.recording_discard),
      ),
    ],
  );
  return discard ?? false;
}
