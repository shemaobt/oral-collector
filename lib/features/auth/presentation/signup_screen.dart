import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_link.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/entrance_glass.dart';
import '../../../shared/widgets/round_button.dart';
import 'entrance_failure.dart';
import 'widgets/entrance_fields.dart';
import 'widgets/hero_panel.dart';
import 'widgets/login_form.dart' show InViewWhileFocused;

@Preview(name: 'Signup Screen', wrapper: previewWrapper)
Widget signupScreenPreview() => const SignupScreen();

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _passwordController = TextEditingController();
  Object? _failure;

  @override
  void dispose() {
    _emailController.dispose();
    _displayNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _failure = null);

    await ref
        .read(authNotifierProvider.notifier)
        .signup(
          _emailController.text.trim(),
          _passwordController.text,
          displayName: _displayNameController.text.trim().isNotEmpty
              ? _displayNameController.text.trim()
              : null,
        );
    if (!mounted) return;
    setState(() => _failure = ref.read(authNotifierProvider).error);
  }

  Widget? _band(AppLocalizations l10n) => switch (_failure) {
    final failure? => EntranceBand(
      key: ObjectKey(failure),
      words: signupFailure(failure, l10n),
    ),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width >= 720;
    final l10n = AppLocalizations.of(context);

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            const Expanded(flex: 4, child: HeroPanel()),
            Expanded(
              flex: 5,
              child: _buildDesktopForm(authState, colors, theme, l10n),
            ),
          ],
        ),
      );
    }

    return Scaffold(body: _buildMobileLayout(authState, colors, theme, l10n));
  }

  Widget _buildDesktopForm(
    AuthState authState,
    AppColorSet colors,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s48),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(RadiusScale.r16),
                    child: Image.asset(
                      'assets/app_icon.png',
                      width: 52,
                      height: 52,
                    ),
                  ),
                  const SizedBox(height: SpacingScale.s32),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: l10n.auth_createWord,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                        TextSpan(
                          text: l10n.auth_account,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: colors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: SpacingScale.s8),
                  Text(
                    l10n.auth_signUpSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.secondary,
                    ),
                  ),
                  const SizedBox(height: SpacingScale.s40),
                  if (_band(l10n) case final band?) ...[
                    band,
                    const SizedBox(height: SpacingScale.s24),
                  ],
                  _buildFormFields(authState, colors, theme, l10n),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(
    AuthState authState,
    AppColorSet colors,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        EntranceGlass(
          sheetTop: 150,
          photo: EntrancePhoto.xingu,
          photoAlignment: const Alignment(0, -0.56),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SpacingScale.s8,
              children: [
                Semantics(
                  header: true,
                  headingLevel: 1,
                  child: Text(
                    l10n.auth_createAccount,
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                ),
                Text(
                  l10n.auth_signUpSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.secondary,
                  ),
                ),
              ],
            ),
            ?_band(l10n),
            Form(
              key: _formKey,
              child: _buildFormFields(authState, colors, theme, l10n),
            ),
          ],
        ),
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + 6,
          start: 18,
          child: RoundButton.sign(
            sign: Sign.back,
            semanticLabel: l10n.auth_backToSignIn,
            onPressed: () => context.go('/login'),
            size: RoundButtonSize.small,
            tone: RoundButtonTone.resting,
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields(
    AuthState authState,
    AppColorSet colors,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final signup = authState.isLoading ? null : _handleSignup;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EntranceField(
          label: l10n.auth_nameLabel,
          hint: l10n.auth_nameHint,
          sign: Sign.person,
          controller: _displayNameController,
          textInputAction: TextInputAction.next,
          validator: (value) => checkName(l10n, value),
        ),
        const SizedBox(height: 18),
        EntranceField(
          label: l10n.auth_emailLabel,
          hint: l10n.auth_emailHint,
          sign: Sign.mail,
          controller: _emailController,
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
                controller: _passwordController,
                textInputAction: TextInputAction.done,
                helper: l10n.auth_passwordHint,
                validator: (value) => checkPassword(l10n, value),
                onFieldSubmitted: (_) => signup?.call(),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: authState.isLoading
                    ? l10n.auth_creatingAccount
                    : l10n.auth_createAccount,
                onPressed: signup,
              ),
            ],
          ),
        ),
        const SizedBox(height: SpacingScale.s4),
        Center(
          child: AppLink(
            label: l10n.auth_haveAccountSignIn,
            onPressed: () => context.go('/login'),
          ),
        ),
        const SizedBox(height: SpacingScale.s16),
      ],
    );
  }
}
