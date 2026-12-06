import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';

class CutSavingRow extends StatelessWidget {
  const CutSavingRow({super.key, required this.heard, required this.label});

  final String heard;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: SpacingScale.s12,
      children: [
        Semantics(
          image: true,
          label: heard,
          child: const AppDisc(
            size: DiscSize.player,
            tone: DiscTone.working,
            child: BrushSign(Sign.scissors, size: 22),
          ),
        ),
        Expanded(child: AppButton(label: label, onPressed: null)),
      ],
    );
  }
}
