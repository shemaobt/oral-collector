import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_cover.dart';
import '../../../shared/widgets/app_disc.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../app_version_providers.dart';
import '../data/store_listing.dart';

class ForcedUpdateScreen extends ConsumerWidget {
  const ForcedUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    return AppCover(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SpacingScale.s16,
        children: [
          const Center(
            child: AppDisc(
              size: DiscSize.huge,
              child: BrushSign(Sign.import, size: 42),
            ),
          ),
          Text(
            l10n.forcedUpdate_title,
            textAlign: TextAlign.center,
            style: text.headlineLarge?.copyWith(fontSize: 44),
          ),
          Text(
            l10n.forcedUpdate_message,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              fontSize: 17,
              color: AppColors.of(context).secondary,
            ),
          ),
          AppButton(
            label: l10n.updateNotice_update,
            onPressed: () => ref.read(openStoreListingProvider)(
              storeListingUri(defaultTargetPlatform),
            ),
          ),
        ],
      ),
    );
  }
}
