import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/brush_sign.dart';
import 'entrance_fields.dart';

const double wideButtonsTop = 22;

class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.onLogin,
    required this.isLoading,
    required this.onGoToSignup,
    required this.onForgotPassword,
    this.buttonsTop = 18,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLogin;
  final bool isLoading;
  final VoidCallback onGoToSignup;
  final VoidCallback onForgotPassword;
  final double buttonsTop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final login = isLoading ? null : onLogin;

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
        InViewWhileFocused(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EntrancePasswordField(
                label: l10n.auth_passwordLabel,
                hint: '••••••••',
                controller: passwordController,
                textInputAction: TextInputAction.done,
                validator: (value) => checkPassword(l10n, value),
                onFieldSubmitted: (_) => login?.call(),
              ),
              const SizedBox(height: SpacingScale.s8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppLink(
                  label: l10n.auth_forgotPassword,
                  onPressed: onForgotPassword,
                ),
              ),
              SizedBox(height: buttonsTop),
              AppButton(
                label: isLoading ? l10n.auth_signingIn : l10n.auth_signIn,
                onPressed: login,
              ),
            ],
          ),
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

class InViewWhileFocused extends StatefulWidget {
  const InViewWhileFocused({super.key, required this.child});

  final Widget child;

  @override
  State<InViewWhileFocused> createState() => _InViewWhileFocusedState();
}

class _InViewWhileFocusedState extends State<InViewWhileFocused>
    with WidgetsBindingObserver {
  bool _focused = false;
  double _statusBar = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _reveal();

  @override
  void didUpdateWidget(InViewWhileFocused oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reveal();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reveal();
  }

  void _reveal() {
    if (!_focused) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = mounted ? context.findRenderObject() : null;
      if (box is! RenderBox || !_focused) return;
      box.showOnScreen(
        rect: Rect.fromLTRB(
          0,
          -_statusBar,
          box.size.width,
          box.size.height + SpacingScale.s8,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    _statusBar = MediaQuery.paddingOf(context).top;
    Form.maybeOf(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) {
        _focused = focused;
        _reveal();
      },
      child: widget.child,
    );
  }
}
