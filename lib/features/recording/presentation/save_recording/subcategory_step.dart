import 'package:flutter/material.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../genre/domain/entities/genre.dart';
import 'save_step_frame.dart';

class SubcategoryStep extends StatelessWidget {
  const SubcategoryStep({
    super.key,
    required this.genre,
    required this.genreName,
    required this.recording,
    required this.onBack,
    required this.onChosen,
    required this.later,
  });

  final Genre genre;
  final String genreName;
  final Widget recording;
  final VoidCallback onBack;
  final ValueChanged<Subcategory> onChosen;
  final Widget later;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SaveStepFrame(
      step: 4,
      onBack: onBack,
      recording: recording,
      title: l10n.saveForm_whatKind(genreName.toLowerCase()),
      later: later,
      body: RowGroup(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
        children: [
          for (final subcategory in genre.subcategories)
            _SubcategoryRow(
              name: localizedSubcategoryName(
                l10n,
                subcategory.name,
                id: subcategory.id,
              ),
              explanation: localizedSubcategoryDescription(
                l10n,
                subcategory.name,
              ),
              onTap: () => onChosen(subcategory),
            ),
        ],
      ),
    );
  }
}

class _SubcategoryRow extends StatelessWidget {
  const _SubcategoryRow({
    required this.name,
    required this.explanation,
    required this.onTap,
  });

  final String name;
  final String? explanation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.of(context).secondary;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: [name, ?explanation].join('. '),
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              spacing: 14,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        name,
                        style: text.bodyLarge?.copyWith(
                          fontSize: 17,
                          height: 1.25,
                        ),
                      ),
                      if (explanation != null)
                        Text(
                          explanation!,
                          style: text.bodySmall?.copyWith(color: muted),
                        ),
                    ],
                  ),
                ),
                BrushSign(Sign.next, size: 14, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
