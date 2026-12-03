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
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_update.dart';
import '../notifiers/project_notifier.dart';

Future<void> showEditProjectSheet(
  BuildContext context, {
  required Project project,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (_) => _EditProjectSheet(project: project),
  );
}

class _EditProjectSheet extends ConsumerStatefulWidget {
  const _EditProjectSheet({required this.project});

  final Project project;

  @override
  ConsumerState<_EditProjectSheet> createState() => _EditProjectSheetState();
}

class _EditProjectSheetState extends ConsumerState<_EditProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.project.name);
  late final _description = TextEditingController(
    text: widget.project.description,
  );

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
    if (!update.isEmpty) {
      await ref
          .read(projectNotifierProvider.notifier)
          .updateProject(project.id, update);
      if (!mounted) return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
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
            const _Title(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                _Labelled(
                  label: l10n.project_projectName,
                  child: AppField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onCard: true,
                    validator: (value) => value == null || value.trim().isEmpty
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
                Padding(
                  padding: const EdgeInsets.only(top: SpacingScale.s8),
                  child: AppButton(label: l10n.common_save, onPressed: _save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.projectSettings_editTitle,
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
            semanticLabel: l10n.common_close,
            onPressed: () => Navigator.pop(context),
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
