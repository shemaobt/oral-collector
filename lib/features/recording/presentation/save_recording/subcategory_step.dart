import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../genre/domain/entities/genre.dart';
import 'save_recording_notifier.dart';
import 'save_step_frame.dart';

class SubcategoryStep extends ConsumerWidget {
  const SubcategoryStep({
    super.key,
    required this.target,
    required this.genre,
    required this.recording,
    required this.onBack,
    required this.onChosen,
    required this.later,
  });

  final SaveRecordingTarget target;
  final Genre genre;
  final Widget recording;
  final VoidCallback onBack;
  final ValueChanged<Subcategory> onChosen;
  final Widget later;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(
      saveRecordingProvider(target).select((s) => s.classifying),
    );
    return SaveStepFrame(
      step: 4,
      onBack: onBack,
      recording: recording,
      title: l10n.saveForm_subcategoryOf(
        localizedGenreHeadingName(l10n, genre.name, id: genre.id),
      ),
      later: later,
      body: RowGroup(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
        children: [
          for (final subcategory in genre.subcategories)
            SaveChoiceRow(
              name: localizedSubcategoryName(
                l10n,
                subcategory.name,
                id: subcategory.id,
              ),
              explanation: localizedSubcategoryDescription(
                l10n,
                subcategory.name,
              ),
              onTap: busy ? null : () => onChosen(subcategory),
            ),
        ],
      ),
    );
  }
}

class SaveChoiceRow extends StatelessWidget {
  const SaveChoiceRow({
    super.key,
    required this.name,
    this.explanation,
    this.chosen = false,
    required this.onTap,
  });

  final String name;
  final String? explanation;
  final bool chosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: chosen,
      enabled: onTap != null,
      label: [name, ?explanation].join('. '),
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        child: AppRow(
          kind: AppRowKind.choice,
          title: name,
          detail: explanation,
          state: BrushSign(
            chosen ? Sign.check : Sign.next,
            size: 14,
            color: chosen
                ? AppColors.of(context).primary
                : AppColors.of(context).secondary,
          ),
        ),
      ),
    );
  }
}
