import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/brush_sign.dart';
import 'entrance_fields.dart';

const _linkHeight = 44.0;
const _buttonHeight = 46.0;
const _belowPassword =
    SpacingScale.s8 + _linkHeight + 18 + _buttonHeight + SpacingScale.s20;

class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.onLogin,
    required this.isLoading,
    required this.onGoToSignup,
    required this.onForgotPassword,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLogin;
  final bool isLoading;
  final VoidCallback onGoToSignup;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final login = isLoading ? null : onLogin;
    final keepSignInClear = const EdgeInsets.all(
      SpacingScale.s20,
    ).copyWith(bottom: MediaQuery.textScalerOf(context).scale(_belowPassword));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
        const SizedBox(height: 18),
        EntrancePasswordField(
          label: l10n.auth_passwordLabel,
          hint: '••••••••',
          controller: passwordController,
          textInputAction: TextInputAction.done,
          validator: (value) => checkPassword(l10n, value),
          onFieldSubmitted: (_) => login?.call(),
          scrollPadding: keepSignInClear,
        ),
        const SizedBox(height: SpacingScale.s8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppLink(
            label: l10n.auth_forgotPassword,
            onPressed: onForgotPassword,
          ),
        ),
        const SizedBox(height: 18),
        AppButton(
          label: isLoading ? l10n.auth_signingIn : l10n.auth_signIn,
          onPressed: login,
        ),
        const SizedBox(height: SpacingScale.s12),
        AppButton(
          label: l10n.auth_createAccount,
          tone: HandCutButtonTone.quiet,
          onPressed: onGoToSignup,
        ),
      ],
    );
  }
}
