import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import 'password_frame.dart';

class PasswordForm extends StatelessWidget {
  const PasswordForm({
    super.key,
    required this.formKey,
    required this.title,
    required this.subtitle,
    required this.field,
    required this.button,
    this.band,
    this.disc = true,
    this.inCard = false,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final String subtitle;
  final Widget field;
  final Widget button;
  final Widget? band;
  final bool disc;
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final band = this.band;
    final gap = inCard ? SpacingScale.s16 : 18.0;
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: inCard ? 0 : 18),
          if (disc)
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppDisc(
                size: DiscSize.sign,
                tone: DiscTone.onCard,
                child: BrushSign(Sign.lock),
              ),
            )
          else
            const SizedBox.shrink(),
          SizedBox(
            height: !disc
                ? 0
                : inCard
                ? SpacingScale.s16
                : 14,
          ),
          Semantics(
            header: true,
            headingLevel: 1,
            child: Text(
              title,
              style: theme.textTheme.displayMedium?.copyWith(
                color: colors.foreground,
              ),
            ),
          ),
          SizedBox(height: inCard ? SpacingScale.s16 : SpacingScale.s8),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondary,
            ),
          ),
          if (band != null) ...[SizedBox(height: gap), band],
          SizedBox(height: gap),
          field,
          SizedBox(height: gap),
          button,
          if (inCard) ...[
            const SizedBox(height: SpacingScale.s16),
            const BackToSignIn(),
          ],
        ],
      ),
    );
  }
}
