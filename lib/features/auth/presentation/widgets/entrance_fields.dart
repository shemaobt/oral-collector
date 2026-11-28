import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';

const _minPasswordLength = 8;

String? checkEmail(AppLocalizations l10n, String? value) {
  if (value == null || value.trim().isEmpty) return l10n.auth_emailRequired;
  if (!value.contains('@') || !value.contains('.')) {
    return l10n.auth_emailInvalid;
  }
  return null;
}

String? checkPassword(AppLocalizations l10n, String? value) {
  if (value == null || value.isEmpty) return l10n.auth_passwordRequired;
  if (value.length < _minPasswordLength) return l10n.auth_passwordTooShort;
  return null;
}

String? checkName(AppLocalizations l10n, String? value) {
  if (value == null || value.trim().isEmpty) return l10n.auth_nameRequired;
  return null;
}

class EntranceField extends StatelessWidget {
  const EntranceField({
    super.key,
    required this.label,
    required this.hint,
    required this.sign,
    required this.controller,
    this.validator,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.autocorrect = true,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final String label;
  final String hint;
  final Sign sign;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool autocorrect;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.of(context).secondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: style),
        const SizedBox(height: SpacingScale.s8),
        AppField(
          controller: controller,
          hint: hint,
          prefixIcon: BrushSign(sign, size: 18),
          suffixIcon: suffix,
          validator: validator,
          obscureText: obscureText,
          keyboardType: keyboardType,
          autocorrect: autocorrect,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
        ),
      ],
    );
  }
}

class EntrancePasswordField extends StatefulWidget {
  const EntrancePasswordField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.sign = Sign.lock,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final Sign sign;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<EntrancePasswordField> createState() => _EntrancePasswordFieldState();
}

class _EntrancePasswordFieldState extends State<EntrancePasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = AppColors.of(context).secondary;
    return EntranceField(
      label: widget.label,
      hint: widget.hint,
      sign: widget.sign,
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _hidden,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      suffix: Pressable(
        onTap: () => setState(() => _hidden = !_hidden),
        label: _hidden
            ? l10n.auth_showPasswordLabel
            : l10n.auth_hidePasswordLabel,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: SpacingScale.s12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrushSign(
                  _hidden ? Sign.eye : Sign.eyeOff,
                  size: 18,
                  color: secondary,
                ),
                const SizedBox(width: 6),
                ExcludeSemantics(
                  child: Text(
                    _hidden ? l10n.auth_showPassword : l10n.auth_hidePassword,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
