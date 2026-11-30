import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/providers.dart';
import '../../../core/errors/app_exception.dart';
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
import 'widgets/password_form.dart';
import 'widgets/password_frame.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

enum _Stage { checking, form, saved, dead }

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  late final String _token = widget.token ?? '';
  late _Stage _stage = _token.isEmpty ? _Stage.dead : _Stage.checking;
  bool _isLoading = false;
  Object? _failure;

  @override
  void initState() {
    super.initState();
    if (_token.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Router.neglect(context, () => context.go('/reset-password'));
    });
    _checkLink();
  }

  Future<void> _checkLink() async {
    _Stage next;
    try {
      final valid = await ref
          .read(authRepositoryProvider)
          .checkResetLink(_token);
      next = valid ? _Stage.form : _Stage.dead;
    } on Exception {
      next = _Stage.form;
    }
    if (mounted && _stage == _Stage.checking) setState(() => _stage = next);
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
      _stage = _Stage.form;
      _isLoading = true;
      _failure = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(_token, _passwordController.text);
      if (mounted) setState(() => _stage = _Stage.saved);
    } on UnauthorizedException {
      if (mounted) setState(() => _stage = _Stage.dead);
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
    final l10n = AppLocalizations.of(context);

    if (PasswordFrame.isWide(context)) {
      return PasswordFrame(
        card: switch (_stage) {
          _Stage.dead => _arrive(_buildDeadLink(l10n, inCard: true)),
          _Stage.saved => _arrive(_buildChanged(l10n, colors, inCard: true)),
          _Stage.checking || _Stage.form => _buildForm(l10n, inCard: true),
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_stage == _Stage.saved)
              const SizedBox(height: 48)
            else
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
              child: switch (_stage) {
                _Stage.dead => _outcome(_buildDeadLink(l10n)),
                _Stage.saved => _outcome(_buildChanged(l10n, colors)),
                _Stage.checking || _Stage.form => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SpacingScale.s16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _buildForm(l10n),
                    ),
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _arrive(Widget child) =>
      Arrive(turn: 0, afterShapes: false, child: child);

  Widget _outcome(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s16),
    child: _arrive(child),
  );

  Widget _buildDeadLink(AppLocalizations l10n, {bool inCard = false}) {
    return EntranceOutcome(
      inCard: inCard,
      foot: inCard ? const BackToSignIn() : null,
      sign: Sign.info,
      tone: DiscTone.failed,
      signLabel: l10n.auth_deadLinkSign,
      title: l10n.auth_invalidResetLink,
      sentence: EntranceSentence(
        text: l10n.auth_invalidResetLinkMessage,
        emphasis: '',
      ),
      button: AppButton(
        label: l10n.auth_requestNewLink,
        onPressed: () => context.go('/forgot-password'),
      ),
    );
  }

  Widget _buildChanged(
    AppLocalizations l10n,
    AppColorSet colors, {
    bool inCard = false,
  }) {
    return EntranceOutcome(
      inCard: inCard,
      sign: Sign.check,
      signColor: colors.info,
      title: l10n.auth_passwordChanged,
      sentence: EntranceSentence(text: l10n.auth_resetSuccess, emphasis: ''),
      button: AppButton(
        label: l10n.auth_signIn,
        onPressed: () => context.go('/login'),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n, {bool inCard = false}) {
    final failure = _failure;
    final save = _isLoading ? null : _handleReset;
    return PasswordForm(
      formKey: _formKey,
      inCard: inCard,
      title: l10n.auth_newPassword,
      subtitle: l10n.auth_resetPasswordSubtitle,
      band: failure == null
          ? null
          : EntranceBand(
              key: ObjectKey(failure),
              words: entranceFailure(failure, l10n),
            ),
      field: EntrancePasswordField(
        label: l10n.auth_passwordLabel,
        hint: '••••••••',
        helper: l10n.auth_passwordHint,
        controller: _passwordController,
        textInputAction: TextInputAction.done,
        validator: (value) => checkPassword(l10n, value),
        onFieldSubmitted: (_) => save?.call(),
      ),
      button: AppButton(
        label: _isLoading ? l10n.auth_saving : l10n.auth_resetPasswordButton,
        onPressed: save,
      ),
    );
  }
}
