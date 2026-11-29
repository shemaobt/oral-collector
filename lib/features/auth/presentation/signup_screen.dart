// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_link.dart';
import '../../../shared/widgets/brush_sign.dart';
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

  List<Widget> _band(AppLocalizations l10n) => [
    if (_failure case final failure?) ...[
      EntranceBand(
        key: ObjectKey(failure),
        words: signupFailure(failure, l10n),
      ),
      const SizedBox(height: SpacingScale.s24),
    ],
  ];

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
                  ..._band(l10n),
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
    final screenHeight = MediaQuery.of(context).size.height;
    final topPadding = MediaQuery.of(context).padding.top;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: screenHeight * 0.38,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(RadiusScale.r32),
                    bottomRight: Radius.circular(RadiusScale.r32),
                  ),
                  child: Image.asset(
                    'assets/hero_woman.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(RadiusScale.r32),
                        bottomRight: Radius.circular(RadiusScale.r32),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.black.withValues(alpha: 0.08),
                          AppColors.black.withValues(alpha: 0.55),
                        ],
                        stops: const [0.25, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: topPadding + 12,
                  left: 16,
                  child: IconButton(
                    onPressed: () => context.go('/login'),
                    tooltip: l10n.auth_backToSignIn,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.black.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(RadiusScale.r12),
                      ),
                      minimumSize: const Size(44, 44),
                    ),
                    icon: const Icon(
                      LucideIcons.arrowLeft,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  right: 28,
                  bottom: 28,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: l10n.auth_createNewline,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: AppColors.white,
                            height: 1.15,
                          ),
                        ),
                        TextSpan(
                          text: l10n.auth_account,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: AppColors.authHeroAccent,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SpacingScale.s28,
              SpacingScale.s24,
              SpacingScale.s28,
              SpacingScale.s24,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.auth_signUpSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.secondary,
                    ),
                  ),
                  const SizedBox(height: SpacingScale.s24),
                  ..._band(l10n),
                  _buildFormFields(authState, colors, theme, l10n),
                ],
              ),
            ),
          ),
        ],
      ),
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
