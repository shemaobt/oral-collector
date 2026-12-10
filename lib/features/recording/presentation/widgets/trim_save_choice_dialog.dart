import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_option.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../trim_edit_decision.dart';

const double _gap = 10;

Future<TrimSaveMode?> showTrimSaveChoiceDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final options = [
    (
      TrimSaveMode.removeStretch,
      Sign.scissors,
      l10n.trim_saveOver,
      l10n.trim_saveOverMeta,
    ),
    (
      TrimSaveMode.saveAsNew,
      Sign.copy,
      l10n.trim_saveAsNew,
      l10n.trim_saveAsNewMeta,
    ),
  ];
  return showAppQuestion<TrimSaveMode>(
    context: context,
    title: l10n.trim_saveCutTitle,
    body: Builder(
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          for (final (mode, sign, title, meta) in options)
            AppOption(
              title: title,
              explanation: meta,
              sign: sign,
              selected: false,
              onCard: true,
              onTap: () => Navigator.of(ctx).pop(mode),
            ),
        ],
      ),
    ),
    actionsBuilder: (ctx) => [
      AppButton(
        label: l10n.common_back,
        tone: HandCutButtonTone.quiet,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(),
      ),
    ],
  );
}
