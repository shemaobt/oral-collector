// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/providers.dart';
import '../../../core/observability/error_reporter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/web/url_history.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_disc.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/round_button.dart';
import 'entrance_failure.dart';
import 'widgets/entrance_fields.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _success = false;
  Object? _failure;

  @override
  void initState() {
    super.initState();
    // Scrub the token from the address bar as soon as we have it, so it is not
    // kept in browser history or leaked via Referer. The value is already held
    // in widget.token, so _handleReset still works after the URL is cleaned.
    if (widget.token?.isNotEmpty ?? false) {
      stripUrlQueryParam('token');
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!_formKey.currentState!.validate()) return;

    final reporter = ref.read(errorReporterProvider);
    setState(() {
      _isLoading = true;
      _failure = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(widget.token!, _passwordController.text);
      if (mounted) setState(() => _success = true);
    } on Exception catch (e, st) {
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
                  horizontal: SpacingScale.s16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: widget.token == null || widget.token!.isEmpty
                        ? _buildInvalidToken(colors, theme, l10n)
                        : _success
                        ? _buildSuccess(colors, theme, l10n)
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

  Widget _buildInvalidToken(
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
            color: colors.error.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(LucideIcons.shieldAlert, color: colors.error, size: 32),
        ),
        const SizedBox(height: SpacingScale.s24),
        Text(
          l10n.auth_invalidResetLink,
          style: theme.textTheme.displayLarge?.copyWith(
            color: colors.foreground,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: SpacingScale.s12),
        Text(
          l10n.auth_invalidResetLinkMessage,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.secondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: SpacingScale.s32),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () => context.go('/forgot-password'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RadiusScale.r16),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: Text(l10n.auth_requestNewLink),
          ),
        ),
        const SizedBox(height: SpacingScale.s16),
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

  Widget _buildSuccess(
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
          child: Icon(LucideIcons.checkCircle, color: colors.accent, size: 32),
        ),
        const SizedBox(height: SpacingScale.s24),
        Text(
          l10n.auth_resetPassword,
          style: theme.textTheme.displayLarge?.copyWith(
            color: colors.foreground,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: SpacingScale.s12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s8),
          child: Text(
            l10n.auth_resetSuccess,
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
          child: ElevatedButton(
            onPressed: () => context.go('/login'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RadiusScale.r16),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: Text(l10n.auth_signIn),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(
    AppColorSet colors,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final failure = _failure;
    final save = _isLoading ? null : _handleReset;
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
              l10n.auth_newPassword,
              style: theme.textTheme.displayMedium?.copyWith(
                color: colors.foreground,
              ),
            ),
          ),
          const SizedBox(height: SpacingScale.s8),
          Text(
            l10n.auth_resetPasswordSubtitle,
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
          EntrancePasswordField(
            label: l10n.auth_passwordLabel,
            hint: '••••••••',
            helper: l10n.auth_passwordHint,
            controller: _passwordController,
            textInputAction: TextInputAction.done,
            validator: (value) => checkPassword(l10n, value),
            onFieldSubmitted: (_) => save?.call(),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: _isLoading
                ? l10n.auth_saving
                : l10n.auth_resetPasswordButton,
            onPressed: save,
          ),
        ],
      ),
    );
  }
}
