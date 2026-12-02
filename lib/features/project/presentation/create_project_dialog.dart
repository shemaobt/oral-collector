// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/utils/error_helpers.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_choice.dart';
import '../../../shared/widgets/app_disc.dart';
import '../../../shared/widgets/app_field.dart';
import '../../../shared/widgets/app_pick_field.dart';
import '../../../shared/widgets/app_rule.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/app_tile.dart';
import '../../../shared/widgets/app_window.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/pressable.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/still_rows.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/providers.dart';
import '../domain/entities/language.dart';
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
    final result = await showAppSheet<Language>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (_) => _LanguagePickerSheet(selected: _selectedLanguage),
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

class _LanguagePickerSheet extends ConsumerStatefulWidget {
  const _LanguagePickerSheet({required this.selected});

  final Language? selected;

  @override
  ConsumerState<_LanguagePickerSheet> createState() =>
      _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends ConsumerState<_LanguagePickerSheet> {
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

  List<Language> _filtered(List<Language> languages) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return languages;
    return languages.where((l) {
      return l.name.toLowerCase().contains(q) ||
          l.code.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _createLanguage() async {
    if (!_addFormKey.currentState!.validate()) return;

    setState(() => _isCreatingLanguage = true);

    try {
      final lang = await ref
          .read(projectRepositoryProvider)
          .createLanguage(
            name: _newNameController.text.trim(),
            code: _newCodeController.text.trim().toLowerCase(),
          );
      final notifier = ref.read(projectNotifierProvider.notifier);
      notifier.setLanguages([
        ...ref.read(projectNotifierProvider).languages,
        lang,
      ]);
      if (!mounted) return;
      Navigator.of(context).pop(lang);
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _isCreatingLanguage = false);
      showErrorNotice(context, e);
    }
  }

  Widget _buildList(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(projectNotifierProvider);
    final filtered = _filtered(state.languages);
    final window = AppWindow.contains(context);
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7 + keyboard,
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(
          bottom: keyboard > 0
              ? keyboard + SpacingScale.s16
              : (window ? 0 : 54),
        ),
        child: Padding(
          padding: window
              ? EdgeInsets.zero
              : const EdgeInsets.fromLTRB(
                  SpacingScale.s20,
                  SpacingScale.s24,
                  SpacingScale.s20,
                  0,
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              _Title(l10n.project_selectLanguageTitle, closing: false),
              AppField(
                controller: _searchController,
                hint: l10n.project_searchLanguages,
                prefixIcon: BrushSign(
                  Sign.search,
                  size: 18,
                  color: AppColors.of(context).secondary,
                ),
                onChanged: (v) => setState(() => _query = v),
                onCard: true,
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.languages.isEmpty && state.isLoading)
                        const StillRows()
                      else if (filtered.isEmpty && state.languages.isNotEmpty)
                        _NoMatch(
                          query: _query.trim(),
                          onAdd: () {
                            _newNameController.text = _query.trim();
                            setState(() => _isAddingNew = true);
                          },
                        ),
                      for (final (index, lang) in filtered.indexed)
                        _LanguageRow(
                          language: lang,
                          chosen: widget.selected?.id == lang.id,
                          last: index == filtered.length - 1,
                          onTap: () => Navigator.of(context).pop(lang),
                        ),
                      if (filtered.isNotEmpty || state.languages.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: AppButton(
                            label: l10n.project_addNewLanguage,
                            sign: Sign.plus,
                            tone: HandCutButtonTone.quietOnCard,
                            onPressed: () =>
                                setState(() => _isAddingNew = true),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAddingNew) return _buildList(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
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
                    l10n.project_addLanguageTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _isAddingNew = false),
                  icon: const Icon(LucideIcons.arrowLeft, size: 20),
                  tooltip: l10n.project_backToList,
                ),
              ],
            ),
          ),
          const SizedBox(height: SpacingScale.s12),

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
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.language,
    required this.chosen,
    required this.last,
    required this.onTap,
  });

  final Language language;
  final bool chosen;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      button: true,
      selected: chosen,
      inMutuallyExclusiveGroup: true,
      label: language.name,
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
              child: Row(
                spacing: 14,
                children: [
                  AppChoice(chosen: chosen, onChosen: onTap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(
                          language.name,
                          style: text.bodyLarge?.copyWith(
                            fontSize: 17,
                            height: 1.25,
                            fontWeight: chosen
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                        Text(
                          language.code.toLowerCase(),
                          style: text.bodySmall?.copyWith(
                            fontSize: 13,
                            color: AppColors.of(context).secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!last) const AppRule(),
          ],
        ),
      ),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.query, required this.onAdd});

  final String query;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppTile(
      padding: const EdgeInsets.symmetric(
        horizontal: SpacingScale.s20,
        vertical: SpacingScale.s24,
      ),
      child: Column(
        spacing: SpacingScale.s12,
        children: [
          const AppDisc(
            size: DiscSize.big,
            tone: DiscTone.onCard,
            child: BrushSign(Sign.globe),
          ),
          Text(
            l10n.project_noLanguagesFound,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.25),
          ),
          AppButton(
            label: l10n.project_addAsNewLanguage(query),
            sign: Sign.plus,
            tone: HandCutButtonTone.quietOnCard,
            size: HandCutButtonSize.small,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
