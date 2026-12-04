import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';

class WebImportDrop extends StatelessWidget {
  const WebImportDrop({super.key, required this.onChoose, this.more = false});

  final VoidCallback? onChoose;
  final bool more;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(
      color: AppColors.of(context).secondary,
    );
    return AppTile(
      padding: EdgeInsets.symmetric(vertical: more ? 26 : 56, horizontal: 20),
      child: Column(
        spacing: more ? 12 : 14,
        children: [
          AppDisc(
            size: more ? DiscSize.notice : DiscSize.empty,
            tone: DiscTone.onCard,
            child: const BrushSign(Sign.import),
          ),
          Text(
            more ? l10n.import_dropMore : l10n.import_dropTitle,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          AppButton(
            label: l10n.import_chooseFiles,
            sign: Sign.folder,
            size: HandCutButtonSize.small,
            tone: more ? HandCutButtonTone.quietOnCard : HandCutButtonTone.ink,
            onPressed: onChoose,
          ),
          Text(
            l10n.import_formatsLine,
            textAlign: TextAlign.center,
            style: muted,
          ),
          if (!more)
            Text(
              l10n.import_needsDescription,
              textAlign: TextAlign.center,
              style: muted,
            ),
        ],
      ),
    );
  }
}
