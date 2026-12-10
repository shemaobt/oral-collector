import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/providers.dart';
import '../../../core/observability/error_reporter.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/round_button.dart';
import 'entrance_failure.dart';
import 'widgets/entrance_fields.dart';
import 'widgets/entrance_outcome.dart';
import 'widgets/password_form.dart';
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
    final l10n = AppLocalizations.of(context);
    final sentTo = _sentTo;

    if (PasswordFrame.isWide(context)) {
      return PasswordFrame(
        card: sentTo == null
            ? _buildForm(l10n, inCard: true)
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
                          child: _buildForm(l10n),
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

  Widget _buildForm(AppLocalizations l10n, {bool inCard = false}) {
    final failure = _failure;
    final send = _isLoading ? null : _handleSubmit;
    return PasswordForm(
      formKey: _formKey,
      inCard: inCard,
      disc: !inCard,
      title: l10n.auth_forgotPassword,
      subtitle: l10n.auth_forgotPasswordSubtitle,
      band: failure == null
          ? null
          : EntranceBand(
              key: ObjectKey(failure),
              words: entranceFailure(failure, l10n),
            ),
      field: EntranceField(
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
      button: AppButton(
        label: _isLoading ? l10n.auth_sending : l10n.auth_sendResetLink,
        onPressed: send,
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
          tone: inCard
              ? HandCutButtonTone.quietOnCard
              : HandCutButtonTone.quiet,
          onPressed: _isLoading ? null : () => _ask(email),
        ),
      ),
    );
  }
}
