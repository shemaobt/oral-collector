import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/tokens.dart';
import '../app_button.dart';
import '../app_disc.dart';
import '../brush_sign.dart';

const double _beak = 22;

class TipBalloon extends StatelessWidget {
  const TipBalloon({
    super.key,
    required this.sign,
    required this.tone,
    required this.title,
    required this.message,
    required this.button,
    required this.onClose,
    required this.maxHeight,
    required this.pointAt,
    required this.above,
  });

  static const cardKey = Key('screen-tip-balloon');

  final Sign sign;
  final DiscTone tone;
  final String title;
  final String message;
  final String button;
  final VoidCallback onClose;
  final double maxHeight;
  final double pointAt;
  final bool above;

  @override
  Widget build(BuildContext context) {
    final AppColorSet colors = AppColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: pointAt - _beak / 2,
          top: above ? null : -_beak / 3,
          bottom: above ? -_beak / 3 : null,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(RadiusScale.r4),
              ),
              child: const SizedBox.square(dimension: _beak),
            ),
          ),
        ),
        ConstrainedBox(
          key: TipBalloon.cardKey,
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(RadiusScale.r24),
              boxShadow: QuestionShadows.of(context),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.all(SpacingScale.s20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: SpacingScale.s16,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(child: _words(context)),
                    ),
                    AppButton(label: button, onPressed: onClose),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _words(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SpacingScale.s16,
      children: [
        Row(
          spacing: SpacingScale.s16,
          children: [
            ExcludeSemantics(
              child: AppDisc(tone: tone, child: BrushSign(sign)),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: text.headlineLarge?.copyWith(fontSize: 32),
                ),
              ),
            ),
          ],
        ),
        Text(message, style: text.bodyMedium?.copyWith(fontSize: 17)),
      ],
    );
  }
}
