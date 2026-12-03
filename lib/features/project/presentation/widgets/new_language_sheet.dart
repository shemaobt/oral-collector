import 'package:flutter/material.dart'
    show TextCapitalization, TextInputAction, Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/error_notice.dart';
import '../../data/providers.dart';
import '../../domain/entities/language.dart';
import '../notifiers/project_notifier.dart';
import 'sheet_parts.dart';

Future<Language?> showNewLanguageSheet(
  BuildContext context, {
  String name = '',
}) {
  return showAppSheet<Language>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (_) => _NewLanguageSheet(name: name),
  );
}

class _NewLanguageSheet extends ConsumerStatefulWidget {
  const _NewLanguageSheet({required this.name});

  final String name;

  @override
  ConsumerState<_NewLanguageSheet> createState() => _NewLanguageSheetState();
}

class _NewLanguageSheetState extends ConsumerState<_NewLanguageSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  final _code = TextEditingController();
  bool _adding = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_adding || !_formKey.currentState!.validate()) return;

    setState(() => _adding = true);

    final projects = ProviderScope.containerOf(context);
    try {
      final language = await projects
          .read(projectRepositoryProvider)
          .createLanguage(
            name: _name.text.trim(),
            code: _code.text.trim().toLowerCase(),
          );
      projects.read(projectNotifierProvider.notifier).setLanguages([
        ...projects.read(projectNotifierProvider).languages,
        language,
      ]);
      if (mounted) Navigator.of(context).pop(language);
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _adding = false);
      showErrorNotice(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return PopScope(
      canPop: !_adding,
      child: SingleChildScrollView(
        padding: AppWindow.contains(context)
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                keyboard > 0
                    ? keyboard + SpacingScale.s16
                    : AppShell.scrollPaddingFor(context),
              ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              SheetTitle(l10n.project_addLanguageTitle, closing: _adding),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: SpacingScale.s4),
                    child: Text(
                      l10n.project_addLanguageSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        height: 1.45,
                        color: AppColors.of(context).secondary,
                      ),
                    ),
                  ),
                  LabelledField(
                    label: l10n.project_languageName,
                    child: AppField(
                      controller: _name,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      onCard: true,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? l10n.project_languageNameRequired
                          : null,
                    ),
                  ),
                  LabelledField(
                    label: l10n.project_languageCode,
                    child: AppField(
                      controller: _code,
                      hint: l10n.project_languageCodeHint,
                      helper: l10n.project_languageCodeHelp,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _add(),
                      onCard: true,
                      validator: (value) => switch (value?.trim() ?? '') {
                        '' => l10n.project_languageCodeRequired,
                        String(length: > 3) => l10n.project_languageCodeTooLong,
                        _ => null,
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: SpacingScale.s8),
                    child: AppButton(
                      label: l10n.project_addLanguage,
                      onPressed: _adding ? null : _add,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
