import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/providers.dart';
import '../../../core/observability/error_reporter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_disc.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/round_button.dart';
import 'entrance_failure.dart';
import 'widgets/entrance_fields.dart';
import 'widgets/entrance_outcome.dart';
import 'widgets/password_frame.dart';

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
  String? _sentTo;
  Object? _failure;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    await _ask(_emailController.text.trim());
  }

  Future<void> _ask(String email) async {
    final reporter = ref.read(errorReporterProvider);
    setState(() {
      _isLoading = true;
      _failure = null;
    });

    try {
      await ref.read(authRepositoryProvider).requestPasswordReset(email);
      if (mounted) setState(() => _sentTo = email);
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
    final sentTo = _sentTo;

    if (PasswordFrame.isWide(context)) {
      return PasswordFrame(
        card: sentTo == null
            ? _buildCardForm(colors, theme, l10n)
            : _buildConfirmation(sentTo, l10n, inCard: true),
      );
    }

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
              child: sentTo == null
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SpacingScale.s16,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: _buildForm(colors, theme, l10n),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SpacingScale.s16,
                      ),
                      child: _buildConfirmation(sentTo, l10n),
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

  Widget _buildCardForm(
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
        spacing: 16,
        children: [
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
          Text(
            l10n.auth_forgotPasswordSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondary,
            ),
          ),
          if (failure != null)
            EntranceBand(
              key: ObjectKey(failure),
              words: entranceFailure(failure, l10n),
            ),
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
          AppButton(
            label: _isLoading ? l10n.auth_sending : l10n.auth_sendResetLink,
            onPressed: send,
          ),
          const BackToSignIn(),
        ],
      ),
    );
  }

  Widget _buildConfirmation(
    String email,
    AppLocalizations l10n, {
    bool inCard = false,
  }) {
    final failure = _failure;
    return Arrive(
      turn: 0,
      afterShapes: false,
      child: EntranceOutcome(
        inCard: inCard,
        foot: inCard ? const BackToSignIn() : null,
        sign: Sign.mail,
        title: l10n.auth_checkYourEmail,
        band: failure == null
            ? null
            : EntranceBand(
                key: ObjectKey(failure),
                words: entranceFailure(failure, l10n),
              ),
        sentence: EntranceSentence(
          text: l10n.auth_resetEmailSent(EntranceSentence.marker),
          emphasis: email,
        ),
        button: AppButton(
          label: _isLoading ? l10n.auth_sending : l10n.auth_resendEmail,
          tone: HandCutButtonTone.quiet,
          onPressed: _isLoading ? null : () => _ask(email),
        ),
      ),
    );
  }
}
