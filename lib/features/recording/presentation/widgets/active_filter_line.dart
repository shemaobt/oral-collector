import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../project/presentation/notifiers/member_notifier.dart';
import '../../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../notifiers/recordings_list_notifier.dart';

class ActiveFilterLine extends ConsumerWidget {
  const ActiveFilterLine({
    super.key,
    required this.onOpen,
    required this.onClear,
  });

  final VoidCallback onOpen;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final names = _names(ref, l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Pressable(
              label: l10n.recordings_activeFilter(names.join(', ')),
              onTap: onOpen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: ExcludeSemantics(
                  child: Row(
                    spacing: 10,
                    children: [
                      BrushSign(
                        Sign.filter,
                        size: 18,
                        color: AppColors.of(context).secondary,
                      ),
                      Expanded(
                        child: Text(
                          names.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppLink(label: l10n.common_clear, onPressed: onClear),
        ],
      ),
    );
  }

  List<String> _names(WidgetRef ref, AppLocalizations l10n) {
    final state = ref.watch(recordingsListNotifierProvider);
    final genres = ref.watch(genreNotifierProvider).genres;
    final genre = genres
        .where((g) => g.id == state.selectedGenreId)
        .firstOrNull;
    final subcategoryId = state.selectedSubcategoryId;
    final subcategory = subcategoryId == null
        ? null
        : ref
              .read(genreNotifierProvider.notifier)
              .getSubcategoryName(subcategoryId);
    final storyteller = ref
        .watch(projectStorytellersNotifierProvider)
        .storytellers
        .where((s) => s.id == state.selectedStorytellerId)
        .firstOrNull;
    final member = ref
        .watch(memberNotifierProvider)
        .members
        .where((m) => m.userId == state.selectedUserId)
        .firstOrNull;
    return [
      if (state.selectedGenreId != null)
        genre == null
            ? l10n.filters_sectionGenre
            : localizedGenreName(l10n, genre.name, id: genre.id),
      if (subcategoryId != null)
        subcategory == null
            ? l10n.moveCategory_subcategory
            : localizedSubcategoryName(l10n, subcategory, id: subcategoryId),
      if (state.selectedStorytellerId != null)
        storyteller?.name ?? l10n.filters_sectionStoryteller,
      if (state.selectedUserId != null)
        member == null
            ? l10n.filters_sectionUser
            : member.displayName ?? member.email,
      if (state.onlyNeedsCleaning) l10n.recordings_filterCleaning,
    ];
  }
}
