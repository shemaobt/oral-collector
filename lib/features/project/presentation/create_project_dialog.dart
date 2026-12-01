// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/utils/error_helpers.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_field.dart';
import '../../../shared/widgets/app_pick_field.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/app_window.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/providers.dart';
import '../domain/entities/language.dart';
import '../domain/repositories/project_repository.dart';
import 'notifiers/project_notifier.dart';

Future<bool?> showCreateProjectSheet(BuildContext context) {
  return showAppSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (_) => const _CreateProjectSheet(),
  );
}

class _CreateProjectSheet extends ConsumerStatefulWidget {
  const _CreateProjectSheet();

  @override
  ConsumerState<_CreateProjectSheet> createState() =>
      _CreateProjectSheetState();
}

class _CreateProjectSheetState extends ConsumerState<_CreateProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  Language? _selectedLanguage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (ref.read(syncNotifierProvider).isOnline) {
        ref.read(projectNotifierProvider.notifier).fetchLanguages();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickLanguage() async {
    final languages = ref.read(projectNotifierProvider).languages;
    final result = await showAppSheet<Language>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (_) => _LanguagePickerSheet(
        languages: languages,
        selected: _selectedLanguage,
        projectRepo: ref.read(projectRepositoryProvider),
        onLanguageCreated: (lang) {
          final current = ref.read(projectNotifierProvider).languages;
          ref.read(projectNotifierProvider.notifier).setLanguages([
            ...current,
            lang,
          ]);
        },
      ),
    );
    if (result != null) {
      setState(() => _selectedLanguage = result);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final language = _selectedLanguage;
    if (language == null) {
      showQuickNotice(
        context,
        l10n.project_languageRequired,
        tone: QuickNoticeTone.failed,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final notice = quickNoticeOf(context);
    final projects = ProviderScope.containerOf(context);
    final description = _descriptionController.text.trim();
    await projects
        .read(projectNotifierProvider.notifier)
        .createProject(
          name: _nameController.text.trim(),
          languageId: language.id,
          description: description.isEmpty ? null : description,
        );

    final error = projects.read(projectNotifierProvider).error;
    if (error != null) {
      if (mounted) setState(() => _isSubmitting = false);
      notice.show(friendlyErrorFor(error, l10n), tone: QuickNoticeTone.failed);
    } else {
      notice.show(l10n.project_created);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    final window = AppWindow.contains(context);
    final bottomPadding = keyboardInset > 0
        ? keyboardInset + SpacingScale.s16
        : AppShell.scrollPaddingFor(context);

    return PopScope(
      canPop: !_isSubmitting,
      child: SingleChildScrollView(
        padding: window
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                bottomPadding,
              ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              _Title(l10n.project_newProject, closing: _isSubmitting),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  _Labelled(
                    label: l10n.admin_projectName,
                    child: AppField(
                      controller: _nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      onCard: true,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? l10n.project_projectNameRequired
                          : null,
                    ),
                  ),
                  _Labelled(
                    label: l10n.project_language,
                    child: AppPickField(
                      placeholder: l10n.project_selectLanguage,
                      value: _selectedLanguage?.name,
                      onTap: _isSubmitting ? null : _pickLanguage,
                      onCard: true,
                    ),
                  ),
                  _Labelled(
                    label: l10n.admin_descriptionOptional,
                    child: AppField(
                      controller: _descriptionController,
                      hint: l10n.project_descriptionHint,
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      onCard: true,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: SpacingScale.s8),
                    child: AppButton(
                      label: l10n.project_createProject,
                      onPressed: _isSubmitting ? null : _submit,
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

class _Title extends StatelessWidget {
  const _Title(this.text, {required this.closing});

  final String text;
  final bool closing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.displayMedium?.copyWith(fontSize: 32, height: 1.1),
            ),
          ),
          RoundButton.sign(
            sign: Sign.plus,
            size: RoundButtonSize.small,
            turns: 0.125,
            tone: RoundButtonTone.onCard,
            semanticLabel: AppLocalizations.of(context).common_close,
            onPressed: closing ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.of(context).secondary,
          ),
        ),
        child,
      ],
    );
  }
}

class _LanguagePickerSheet extends StatefulWidget {
  const _LanguagePickerSheet({
    required this.languages,
    required this.selected,
    required this.projectRepo,
    required this.onLanguageCreated,
  });

  final List<Language> languages;
  final Language? selected;
  final ProjectRepository projectRepo;
  final void Function(Language) onLanguageCreated;

  @override
  State<_LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<_LanguagePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  bool _isAddingNew = false;
  final _newNameController = TextEditingController();
  final _newCodeController = TextEditingController();
  final _addFormKey = GlobalKey<FormState>();
  bool _isCreatingLanguage = false;

  @override
  void dispose() {
    _searchController.dispose();
    _newNameController.dispose();
    _newCodeController.dispose();
    super.dispose();
  }

  List<Language> get _filtered {
    if (_query.isEmpty) return widget.languages;
    final q = _query.toLowerCase();
    return widget.languages.where((l) {
      return l.name.toLowerCase().contains(q) ||
          l.code.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _createLanguage() async {
    if (!_addFormKey.currentState!.validate()) return;

    setState(() => _isCreatingLanguage = true);

    try {
      final lang = await widget.projectRepo.createLanguage(
        name: _newNameController.text.trim(),
        code: _newCodeController.text.trim().toLowerCase(),
      );
      widget.onLanguageCreated(lang);
      if (!mounted) return;
      Navigator.of(context).pop(lang);
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _isCreatingLanguage = false);
      showErrorNotice(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final filtered = _filtered;
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    final navBarPadding = keyboardInset > 0
        ? keyboardInset + 16
        : AppShell.scrollPaddingFor(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: SpacingScale.s24),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s24),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _isAddingNew
                        ? l10n.project_addLanguageTitle
                        : l10n.project_selectLanguageTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (_isAddingNew)
                  IconButton(
                    onPressed: () => setState(() => _isAddingNew = false),
                    icon: const Icon(LucideIcons.arrowLeft, size: 20),
                    tooltip: l10n.project_backToList,
                  ),
              ],
            ),
          ),
          const SizedBox(height: SpacingScale.s12),

          if (_isAddingNew) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                SpacingScale.s24,
                0,
                SpacingScale.s24,
                navBarPadding,
              ),
              child: Form(
                key: _addFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.project_addLanguageSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.secondary,
                      ),
                    ),
                    const SizedBox(height: SpacingScale.s16),
                    TextFormField(
                      controller: _newNameController,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: l10n.project_languageName,
                        hintText: l10n.project_languageNameHint,
                      ),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.project_languageNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: SpacingScale.s12),
                    TextFormField(
                      controller: _newCodeController,
                      decoration: InputDecoration(
                        labelText: l10n.project_languageCode,
                        hintText: l10n.project_languageCodeHint,
                      ),
                      textCapitalization: TextCapitalization.none,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _createLanguage(),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.project_languageCodeRequired;
                        }
                        if (v.trim().length > 3) {
                          return l10n.project_languageCodeTooLong;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: SpacingScale.s20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isCreatingLanguage ? null : _createLanguage,
                        child: _isCreatingLanguage
                            ? const SizedBox(
                                width: SpacingScale.s20,
                                height: SpacingScale.s20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : Text(l10n.project_addLanguage),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s24),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.project_searchLanguages,
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(LucideIcons.x, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: SpacingScale.s16,
                    vertical: SpacingScale.s12,
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: SpacingScale.s8),

            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(SpacingScale.s32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.globe,
                            size: 36,
                            color: colors.secondary.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: SpacingScale.s12),
                          Text(
                            l10n.project_noLanguagesFound,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.secondary,
                            ),
                          ),
                          const SizedBox(height: SpacingScale.s16),
                          TextButton.icon(
                            onPressed: () {
                              _newNameController.text = _query;
                              setState(() => _isAddingNew = true);
                            },
                            icon: const Icon(LucideIcons.plus, size: 16),
                            label: Text(l10n.project_addAsNewLanguage(_query)),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.only(bottom: navBarPadding),
                      itemCount: filtered.length + 1,
                      itemBuilder: (context, index) {
                        if (index == filtered.length) {
                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colors.info.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  RadiusScale.r8,
                                ),
                              ),
                              child: Icon(
                                LucideIcons.plus,
                                size: 18,
                                color: colors.info,
                              ),
                            ),
                            title: Text(
                              l10n.project_addNewLanguage,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.info,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () => setState(() => _isAddingNew = true),
                          );
                        }

                        final lang = filtered[index];
                        final isSelected = widget.selected?.id == lang.id;

                        return ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colors.accent.withValues(alpha: 0.12)
                                  : colors.surfaceAlt,
                              borderRadius: BorderRadius.circular(
                                RadiusScale.r8,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                lang.code.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isSelected
                                      ? colors.accent
                                      : colors.secondary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            lang.name,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  LucideIcons.check,
                                  size: 18,
                                  color: colors.accent,
                                )
                              : null,
                          onTap: () => Navigator.of(context).pop(lang),
                        );
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
