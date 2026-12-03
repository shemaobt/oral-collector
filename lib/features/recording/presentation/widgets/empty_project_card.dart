import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';

class EmptyProjectCard extends ConsumerWidget {
  const EmptyProjectCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return AppTile(
      padding: const EdgeInsets.symmetric(
        horizontal: SpacingScale.s20,
        vertical: 30,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: SpacingScale.s12,
        children: [
          AppDisc(
            size: DiscSize.sign,
            tone: DiscTone.onCard,
            child: BrushSign(Sign.mic, color: colors.mic),
          ),
          Text(
            l10n.recordings_emptyProjectTitle,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            l10n.recordings_emptyProjectHint,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              fontSize: 15,
              color: colors.secondary,
            ),
          ),
          AppButton(
            label: l10n.nav_record,
            size: HandCutButtonSize.small,
            onPressed: () => openScreen<void>(context, ref, '/record'),
          ),
        ],
      ),
    );
  }
}
