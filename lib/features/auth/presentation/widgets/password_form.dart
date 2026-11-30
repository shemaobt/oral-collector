import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';

class PasswordForm extends StatelessWidget {
  const PasswordForm({
    super.key,
    required this.formKey,
    required this.title,
    required this.subtitle,
    required this.field,
    required this.button,
    this.band,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final String subtitle;
  final Widget field;
  final Widget button;
  final Widget? band;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final band = this.band;
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppDisc(
              size: DiscSize.sign,
              tone: DiscTone.onCard,
              child: BrushSign(Sign.lock),
            ),
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: SpacingScale.s8),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondary,
            ),
          ),
          if (band != null) ...[const SizedBox(height: 18), band],
          const SizedBox(height: 18),
          field,
          const SizedBox(height: 18),
          button,
        ],
      ),
    );
  }
}
