// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/brush_sign.dart';
import 'entrance_fields.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.onLogin,
    required this.isLoading,
    required this.colors,
    required this.theme,
    required this.onGoToSignup,
    required this.onForgotPassword,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLogin;
  final bool isLoading;
  final AppColorSet colors;
  final ThemeData theme;
  final VoidCallback onGoToSignup;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EntranceField(
          label: l10n.auth_emailLabel,
          hint: l10n.auth_emailHint,
          sign: Sign.mail,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          validator: (value) => checkEmail(l10n, value),
        ),
        const SizedBox(height: SpacingScale.s20),
        EntrancePasswordField(
          label: l10n.auth_passwordLabel,
          hint: '\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022',
          controller: passwordController,
          textInputAction: TextInputAction.done,
          validator: (value) => checkPassword(l10n, value),
          onFieldSubmitted: (_) => onLogin(),
        ),
        const SizedBox(height: SpacingScale.s8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onForgotPassword,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 36),
              padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s4),
            ),
            child: Text(
              l10n.auth_forgotPassword,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.accent,
              ),
            ),
          ),
        ),
        const SizedBox(height: SpacingScale.s20),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: isLoading ? null : onLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RadiusScale.r16),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: isLoading
                ? const SizedBox(
                    width: SpacingScale.s24,
                    height: SpacingScale.s24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(l10n.auth_signIn),
          ),
        ),
        const SizedBox(height: SpacingScale.s24),

        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.auth_noAccount,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.secondary,
                ),
              ),
              TextButton(
                onPressed: onGoToSignup,
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: SpacingScale.s8,
                  ),
                ),
                child: Text(
                  l10n.auth_signUp,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
