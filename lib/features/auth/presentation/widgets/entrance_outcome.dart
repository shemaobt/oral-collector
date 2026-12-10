import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';

class EntranceOutcome extends StatelessWidget {
  const EntranceOutcome({
    super.key,
    required this.sign,
    required this.title,
    required this.sentence,
    required this.button,
    this.band,
    this.tone = DiscTone.onCard,
    this.signColor,
    this.signLabel,
    this.foot,
    this.inCard = false,
  });

  final Sign sign;
  final String title;
  final Widget sentence;
  final Widget button;
  final Widget? band;
  final DiscTone tone;
  final Color? signColor;
  final String? signLabel;
  final Widget? foot;
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final band = this.band;
    if (inCard) return _card(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 110),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (band != null) ...[
                        SizedBox(width: double.infinity, child: band),
                        const SizedBox(height: 18),
                      ],
                      AppDisc(
                        size: DiscSize.sign,
                        tone: tone,
                        child: BrushSign(
                          sign,
                          color: signColor,
                          label: signLabel,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Semantics(
                        header: true,
                        headingLevel: 1,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displayMedium
                              ?.copyWith(
                                color: AppColors.of(context).foreground,
                              ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      sentence,
                      const SizedBox(height: 22),
                      SizedBox(width: double.infinity, child: button),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final band = this.band;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: SpacingScale.s16,
      children: [
        if (band != null) SizedBox(width: double.infinity, child: band),
        AppDisc(
          size: DiscSize.sign,
          tone: tone,
          child: BrushSign(sign, color: signColor, label: signLabel),
        ),
        Semantics(
          header: true,
          headingLevel: 1,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: AppColors.of(context).foreground,
            ),
          ),
        ),
        sentence,
        SizedBox(width: double.infinity, child: button),
        ?foot,
      ],
    );
  }
}

class EntranceSentence extends StatelessWidget {
  const EntranceSentence({
    super.key,
    required this.text,
    required this.emphasis,
  });

  static const marker = '';

  final String text;
  final String emphasis;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final base = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: colors.secondary,
    );
    final parts = text.split(marker);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Text.rich(
        TextSpan(
          children: [
            for (var i = 0; i < parts.length; i++) ...[
              if (i > 0)
                TextSpan(
                  text: emphasis,
                  style: base?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.foreground,
                  ),
                ),
              TextSpan(text: parts[i]),
            ],
          ],
        ),
        textAlign: TextAlign.center,
        style: base,
      ),
    );
  }
}
