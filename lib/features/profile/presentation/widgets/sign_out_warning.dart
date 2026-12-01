// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_question.dart';

String pendingOnDeviceMessage(
  AppLocalizations l10n, {
  required int unsent,
  required int unsaved,
}) {
  if (unsaved == 0) return l10n.profile_leavePendingUnsent(unsent);
  if (unsent == 0) return l10n.profile_leavePendingUnsaved(unsaved);
  return l10n.profile_leavePendingBoth(unsent, unsaved);
}

Future<bool> confirmSignOutWithPending(
  BuildContext context, {
  required int unsent,
  required int unsaved,
}) async {
  if (unsent + unsaved == 0) return true;
  final l10n = AppLocalizations.of(context);
  final leave = await showAppQuestion<bool>(
    context: context,
    title: l10n.profile_leavePendingTitle,
    message: pendingOnDeviceMessage(l10n, unsent: unsent, unsaved: unsaved),
    actionsBuilder: (ctx) => [
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(false),
        child: Text(l10n.common_cancel),
      ),
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(true),
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(ctx).colorScheme.error,
        ),
        child: Text(l10n.profile_leaveAnyway),
      ),
    ],
  );
  return leave ?? false;
}
