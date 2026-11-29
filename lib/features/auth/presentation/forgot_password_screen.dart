// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/providers.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/observability/error_reporter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_disc.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/round_button.dart';
import 'entrance_failure.dart';
import 'widgets/entrance_fields.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;
  Object? _failure;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final reporter = ref.read(errorReporterProvider);
    setState(() {
      _isLoading = true;
      _failure = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(_emailController.text.trim());
      if (mounted) setState(() => _emailSent = true);
    } on AppException catch (e, st) {
      reporter.reportError(e, st);
      if (mounted) setState(() => _failure = e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 6, start: 18),
              child: RoundButton.sign(
                sign: Sign.back,
                semanticLabel: l10n.auth_backToSignIn,
                onPressed: () => context.go('/login'),
                size: RoundButtonSize.small,
                tone: RoundButtonTone.resting,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: SpacingScale.s28,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: _emailSent
                        ? _buildConfirmation(colors, theme, l10n)
                        : _buildForm(colors, theme, l10n),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(
    AppColorSet colors,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final failure = _failure;
    final send = _isLoading ? null : _handleSubmit;
    return Form(
      key: _formKey,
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
              l10n.auth_forgotPassword,
              style: theme.textTheme.displayMedium?.copyWith(
                color: colors.foreground,
              ),
            ),
          ),
          const SizedBox(height: SpacingScale.s8),
          Text(
            l10n.auth_forgotPasswordSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondary,
            ),
          ),
          if (failure != null) ...[
            const SizedBox(height: 18),
            EntranceBand(
              key: ObjectKey(failure),
              words: entranceFailure(failure, l10n),
            ),
          ],
          const SizedBox(height: 18),
          EntranceField(
            label: l10n.auth_emailLabel,
            hint: l10n.auth_emailHint,
            sign: Sign.mail,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            validator: (value) => checkEmail(l10n, value),
            onFieldSubmitted: (_) => send?.call(),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: _isLoading ? l10n.auth_sending : l10n.auth_sendResetLink,
            onPressed: send,
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmation(
    AppColorSet colors,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: colors.accent.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(LucideIcons.mailCheck, color: colors.accent, size: 32),
        ),
        const SizedBox(height: SpacingScale.s24),
        Text(
          l10n.auth_checkYourEmail,
          style: theme.textTheme.displayLarge?.copyWith(
            color: colors.foreground,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: SpacingScale.s12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s8),
          child: Text(
            l10n.auth_resetEmailSent(_emailController.text.trim()),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: SpacingScale.s32),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton(
            onPressed: _isLoading
                ? null
                : () {
                    setState(() => _emailSent = false);
                    _handleSubmit();
                  },
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.foreground,
              side: BorderSide(color: colors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RadiusScale.r16),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: Text(l10n.auth_resendEmail),
          ),
        ),
        const SizedBox(height: SpacingScale.s24),
        TextButton(
          onPressed: () => context.go('/login'),
          child: Text(
            l10n.auth_backToLogin,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.accent,
            ),
          ),
        ),
      ],
    );
  }
}
