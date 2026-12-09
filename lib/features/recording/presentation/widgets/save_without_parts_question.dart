import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/app_word_button.dart';

Future<bool> askToSaveWithoutParts(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final save = await showAppQuestion<bool>(
    context: context,
    title: l10n.trim_saveWithoutPartsQuestion,
    message: l10n.trim_saveWithoutPartsBody,
    actionsBuilder: (ctx) => [
      AppWordButton(
        label: l10n.common_save,
        onPressed: () => Navigator.of(ctx).pop(true),
      ),
      AppButton(
        label: l10n.common_cancel,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(false),
      ),
    ],
  );
  return save ?? false;
}
