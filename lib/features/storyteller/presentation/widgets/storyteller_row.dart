import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../domain/entities/storyteller.dart';

const double _minHeight = 64;
const double _air = 8;
const double _gap = 14;
const double _nameSize = 17;
const double _signSize = 14;

String storytellerInitials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((word) => word.isNotEmpty)
    .take(2)
    .map((word) => word.characters.first)
    .join()
    .toUpperCase();

class StorytellerRow extends StatelessWidget {
  const StorytellerRow({super.key, required this.storyteller, this.onTap});

  final Storyteller storyteller;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final place = storyteller.location;
    final age = storyteller.age;
    final meta = [
      if (place != null && place.isNotEmpty) place,
      ?(age == null ? null : l10n.storyteller_ageYearsShort(age)),
    ].join(' · ');
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _air),
        child: Row(
          spacing: _gap,
          children: [
            AppDisc(
              tone: DiscTone.onCard,
              child: Text(
                storytellerInitials(storyteller.name),
                style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    storyteller.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(fontSize: _nameSize),
                  ),
                  if (meta.isNotEmpty)
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: colors.secondary),
                    ),
                ],
              ),
            ),
            if (onTap != null)
              BrushSign(Sign.next, size: _signSize, color: colors.secondary),
          ],
        ),
      ),
    );
    return KeyedSubtree(
      key: ValueKey('storyteller-${storyteller.id}'),
      child: onTap == null ? row : Pressable(onTap: onTap, child: row),
    );
  }
}
