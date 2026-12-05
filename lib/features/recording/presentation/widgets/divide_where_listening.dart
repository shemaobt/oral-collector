import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/brush_sign.dart';

class DivideWhereListening extends StatelessWidget {
  const DivideWhereListening({
    super.key,
    required this.position,
    required this.onDivide,
  });

  final Duration position;
  final VoidCallback? onDivide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s4),
      child: Row(
        spacing: SpacingScale.s16,
        children: [
          Expanded(
            child: Text(
              l10n.trim_webWaveHint,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 15,
                color: AppColors.of(context).secondary,
              ),
            ),
          ),
          AppButton(
            label: l10n.trim_divideAtTime(formatClock(position)),
            sign: Sign.scissors,
            tone: HandCutButtonTone.quiet,
            size: HandCutButtonSize.small,
            onPressed: onDivide,
          ),
        ],
      ),
    );
  }
}
