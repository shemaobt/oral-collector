import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_disc.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/app_word_button.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../app_version_providers.dart';
import '../data/store_listing.dart';

Future<void> showUpdateNotice(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final openStoreListing = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(openStoreListingProvider);
  return showAppCrestedQuestion<void>(
    context: context,
    crest: const AppDisc(
      size: DiscSize.huge,
      tone: DiscTone.action,
      pressable: true,
      child: BrushSign(Sign.import, size: 42),
    ),
    title: l10n.updateNotice_title,
    message: l10n.updateNotice_message,
    actionsBuilder: (c) => [
      AppButton(
        label: l10n.updateNotice_update,
        onPressed: () {
          Navigator.of(c).pop();
          openStoreListing(storeListingUri(defaultTargetPlatform));
        },
      ),
      AppWordButton(
        label: l10n.common_notNow,
        quiet: true,
        minHeight: 48,
        onPressed: () => Navigator.of(c).pop(),
      ),
    ],
  );
}
