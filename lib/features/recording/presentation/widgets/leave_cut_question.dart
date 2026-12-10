import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/app_word_button.dart';

Future<bool> askToLeaveCut(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final leave = await showAppQuestion<bool>(
    context: context,
    title: l10n.trim_leaveQuestion,
    message: l10n.trim_leaveBody,
    actionsBuilder: (ctx) => [
      AppWordButton(
        label: l10n.trim_leaveAction,
        onPressed: () => Navigator.of(ctx).pop(true),
      ),
      AppButton(
        label: l10n.common_continue,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(false),
      ),
    ],
  );
  return leave ?? false;
}
