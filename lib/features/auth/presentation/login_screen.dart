import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_mark.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/entrance_glass.dart';
import '../../../shared/widgets/status_banner.dart';
import 'entrance_failure.dart';
import 'widgets/hero_panel.dart';
import 'widgets/login_form.dart';

@Preview(name: 'Login Screen', wrapper: previewWrapper)
Widget loginScreenPreview() => const LoginScreen();

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  Object? _failure;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _failure = null);

    await ref
        .read(authNotifierProvider.notifier)
        .login(_emailController.text.trim(), _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isWide = MediaQuery.of(context).size.width >= 720;
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        setState(() => _failure = next.error);
      }
    });

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            const Expanded(flex: 4, child: HeroPanel()),
            Expanded(
              flex: 5,
              child: _buildDesktopForm(authState, colors, l10n),
            ),
          ],
        ),
      );
    }

    return Scaffold(body: _buildMobileLayout(authState, colors, l10n));
  }

  Widget? _band(AppLocalizations l10n) {
    final failure = _failure;
    if (failure == null) return null;
    final words = entranceFailure(failure, l10n);
    return Arrive(
      key: ObjectKey(failure),
      turn: 0,
      child: Semantics(
        liveRegion: true,
        child: StatusBanner(
          tone: StatusBannerTone.failed,
          sign: Sign.info,
          title: words.title,
          text: words.body,
          margin: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildMobileLayout(
    AuthState authState,
    AppColorSet colors,
    AppLocalizations l10n,
  ) {
    final text = Theme.of(context).textTheme;
    final band = _band(l10n);
    return EntranceGlass(
      sheetTop: 178,
      children: [
        Row(
          spacing: 10,
          children: [
            const AppMark(),
            Flexible(
              child: Text(
                l10n.auth_oralCollector,
                style: text.titleLarge?.copyWith(color: colors.foreground),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: SpacingScale.s8,
          children: [
            Semantics(
              header: true,
              headingLevel: 1,
              child: Text(
                l10n.auth_welcomeBack,
                style: text.displayMedium?.copyWith(color: colors.foreground),
              ),
            ),
            Text(
              l10n.auth_signInSubtitle,
              style: text.bodyMedium?.copyWith(color: colors.secondary),
            ),
          ],
        ),
        ?band,
        Form(
          key: _formKey,
          child: LoginForm(
            emailController: _emailController,
            passwordController: _passwordController,
            onLogin: _handleLogin,
            isLoading: authState.isLoading,
            onGoToSignup: () => context.go('/signup'),
            onForgotPassword: () => context.go('/forgot-password'),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopForm(
    AuthState authState,
    AppColorSet colors,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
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
                          text: l10n.auth_welcome,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                        TextSpan(
                          text: l10n.auth_back,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: colors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: SpacingScale.s8),
                  Text(
                    l10n.auth_signInSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.secondary,
                    ),
                  ),
                  const SizedBox(height: SpacingScale.s40),
                  if (_band(l10n) case final band?) ...[
                    band,
                    const SizedBox(height: SpacingScale.s24),
                  ],
                  LoginForm(
                    emailController: _emailController,
                    passwordController: _passwordController,
                    onLogin: _handleLogin,
                    isLoading: authState.isLoading,
                    onGoToSignup: () => context.go('/signup'),
                    onForgotPassword: () => context.go('/forgot-password'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
