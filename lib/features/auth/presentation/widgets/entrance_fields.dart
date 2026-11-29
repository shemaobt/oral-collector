import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_password_field.dart';
import '../../../../shared/widgets/brush_sign.dart';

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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppColors.of(context).secondary),
    );
  }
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: SpacingScale.s8),
        AppField(
          controller: controller,
          hint: hint,
          prefixIcon: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: BrushSign(sign, size: 18),
          ),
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

class EntrancePasswordField extends StatelessWidget {
  const EntrancePasswordField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.sign = Sign.lock,
    this.textInputAction,
    this.onFieldSubmitted,
    this.scrollPadding = const EdgeInsets.all(20),
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final Sign sign;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final EdgeInsets scrollPadding;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: SpacingScale.s8),
        AppPasswordField(
          hint: hint,
          sign: sign,
          controller: controller,
          validator: validator,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
          scrollPadding: scrollPadding,
        ),
      ],
    );
  }
}
