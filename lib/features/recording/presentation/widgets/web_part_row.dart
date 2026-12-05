import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/round_button.dart';

class WebPartRow extends StatelessWidget {
  const WebPartRow({
    super.key,
    required this.number,
    required this.times,
    required this.classification,
    required this.out,
    required this.playing,
    this.onOpen,
    this.onListen,
    this.onTakeOut,
    this.onBringBack,
  });

  final int number;
  final String times;
  final String classification;
  final bool out;
  final bool playing;
  final VoidCallback? onOpen;
  final VoidCallback? onListen;
  final VoidCallback? onTakeOut;
  final VoidCallback? onBringBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final title = text.bodyLarge!.copyWith(
      color: out ? colors.secondary : colors.foreground,
    );
    final area = Row(
      spacing: SpacingScale.s12,
      children: [
        AppDisc(
          tone: DiscTone.onCard,
          child: BrushSign(out ? Sign.scissors : Sign.tag),
        ),
        Expanded(
          child: Column(
            spacing: 2,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: l10n.trim_partNumber(number),
                  style: title.copyWith(fontWeight: FontWeight.w600),
                  children: [
                    TextSpan(
                      text: ' · $times',
                      style: title.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                out ? l10n.trim_partOut : classification,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall!.copyWith(color: colors.secondary),
              ),
            ],
          ),
        ),
      ],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 68),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Pressable(
                onTap: onOpen,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: area,
                ),
              ),
            ),
            if (out)
              AppLink(
                label: l10n.common_back,
                sign: Sign.undo,
                onPressed: onBringBack,
              )
            else ...[
              RoundButton.sign(
                sign: playing ? Sign.pause : Sign.play,
                semanticLabel: l10n.trim_listenPart(number),
                onPressed: onListen,
                size: RoundButtonSize.small,
                tone: RoundButtonTone.onCard,
              ),
              AppWordButton(
                label: l10n.trim_partTakeOut,
                semanticLabel: l10n.trim_partTakeOutLabel(number),
                small: true,
                padding: const EdgeInsetsDirectional.only(
                  start: SpacingScale.s12,
                  end: SpacingScale.s4,
                ),
                onPressed: onTakeOut,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
