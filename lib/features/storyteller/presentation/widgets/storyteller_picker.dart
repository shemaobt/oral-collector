// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../domain/entities/storyteller.dart';
import 'storyteller_picker_sheet.dart';

Future<Storyteller?> showStorytellerPickerSheet(
  BuildContext context, {
  required String projectId,
  bool showAddNew = false,
  String? chosenId,
}) => chooseStorytellerOrAdd(
  context,
  projectId: projectId,
  choose: () => showAppSheet<Object?>(
    context: context,
    isScrollControlled: true,
    scrollable: false,
    useSafeArea: true,
    builder: (_) => StorytellerPickerSheet(
      projectId: projectId,
      showAddNew: showAddNew,
      chosenId: chosenId,
    ),
  ),
);

Future<Storyteller?> chooseStorytellerOrAdd(
  BuildContext context, {
  required String projectId,
  required Future<Object?> Function() choose,
}) async {
  while (true) {
    final result = await choose();
    if (result is! NewStorytellerRequest || !context.mounted) {
      return result as Storyteller?;
    }
    final created = await context.push<Storyteller>(
      '/project/$projectId/storytellers/new',
    );
    if (created != null || !context.mounted) return created;
  }
}

class StorytellerPicker extends ConsumerWidget {
  final String projectId;
  final Storyteller? selected;
  final ValueChanged<Storyteller?> onChanged;
  final bool showAddNew;

  const StorytellerPicker({
    super.key,
    required this.projectId,
    required this.selected,
    required this.onChanged,
    this.showAddNew = false,
  });

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final result = await showStorytellerPickerSheet(
      context,
      projectId: projectId,
      showAddNew: showAddNew,
      chosenId: selected?.id,
    );
    if (result != null) {
      onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: () => _open(context, ref),
      borderRadius: BorderRadius.circular(RadiusScale.r12),
      child: Container(
        padding: const EdgeInsets.all(SpacingScale.s16),
        decoration: BoxDecoration(
          color: colors.surfaceAlt,
          borderRadius: BorderRadius.circular(RadiusScale.r12),
          border: Border.all(color: colors.border.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.user, size: 18, color: colors.secondary),
            const SizedBox(width: SpacingScale.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.detail_storyteller,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.foreground.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selected?.name ?? l10n.storyteller_selectHint,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selected == null
                          ? colors.foreground.withValues(alpha: 0.45)
                          : colors.foreground,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronDown,
              size: 18,
              color: colors.foreground.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
