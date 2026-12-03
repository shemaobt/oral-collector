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
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_update.dart';
import '../notifiers/project_notifier.dart';

Future<void> showEditProjectSheet(
  BuildContext context, {
  required Project project,
  required void Function(String name, String? description) onSaved,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (_) => _EditProjectSheet(project: project, onSaved: onSaved),
  );
}

class _EditProjectSheet extends ConsumerStatefulWidget {
  const _EditProjectSheet({required this.project, required this.onSaved});

  final Project project;
  final void Function(String name, String? description) onSaved;

  @override
  ConsumerState<_EditProjectSheet> createState() => _EditProjectSheetState();
}

class _EditProjectSheetState extends ConsumerState<_EditProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.project.name);
  late final _description = TextEditingController(
    text: widget.project.description,
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final project = widget.project;
    final name = _name.text.trim();
    final description = _description.text.trim();
    final described = description != (project.description ?? '');
    final update = ProjectUpdate(
      name: name != project.name ? name : null,
      description: described && description.isNotEmpty ? description : null,
      clearDescription: described && description.isEmpty,
    );
    if (update.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _saving = true);

    final l10n = AppLocalizations.of(context);
    final notice = quickNoticeOf(context);
    final onSaved = widget.onSaved;
    final projects = ProviderScope.containerOf(context);
    await projects
        .read(projectNotifierProvider.notifier)
        .updateProject(project.id, update);

    final state = projects.read(projectNotifierProvider);
    if (state.error != null) {
      if (mounted) setState(() => _saving = false);
      notice.show(
        l10n.projectSettings_saveFailed,
        tone: QuickNoticeTone.failed,
      );
      return;
    }

    final stored = state.projects.where((p) => p.id == project.id).firstOrNull;
    onSaved(
      stored?.name ?? name,
      stored == null
          ? (description.isEmpty ? null : description)
          : stored.description,
    );
    notice.show(l10n.projectSettings_updated);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final window = AppWindow.contains(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final onSave = _saving ? null : _save;
    return PopScope(
      canPop: !_saving,
      child: SingleChildScrollView(
        padding: window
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
              _Title(window: window, closing: _saving),
              Padding(
                padding: EdgeInsets.only(top: window ? SpacingScale.s4 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    _Labelled(
                      label: l10n.admin_projectName,
                      child: AppField(
                        controller: _name,
                        autofocus: window,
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
                      label: l10n.admin_descriptionOptional,
                      child: AppField(
                        controller: _description,
                        minLines: 3,
                        maxLines: 6,
                        lineHeight: 1.45,
                        textCapitalization: TextCapitalization.sentences,
                        onCard: true,
                      ),
                    ),
                    if (!window)
                      Padding(
                        padding: const EdgeInsets.only(top: SpacingScale.s8),
                        child: AppButton(
                          label: l10n.common_save,
                          onPressed: onSave,
                        ),
                      ),
                  ],
                ),
              ),
              if (window)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 10,
                    children: [
                      AppButton(
                        label: l10n.common_cancel,
                        tone: HandCutButtonTone.quietOnCard,
                        size: HandCutButtonSize.small,
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                      AppButton(
                        label: l10n.common_save,
                        size: HandCutButtonSize.small,
                        onPressed: onSave,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.window, required this.closing});

  final bool window;
  final bool closing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = Text(
      l10n.projectSettings_editTitle,
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
        fontSize: window ? 30 : 32,
        height: 1.1,
      ),
    );
    if (window) return title;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(child: title),
          RoundButton.sign(
            sign: Sign.plus,
            size: RoundButtonSize.small,
            turns: 0.125,
            tone: RoundButtonTone.onCard,
            semanticLabel: l10n.common_close,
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
