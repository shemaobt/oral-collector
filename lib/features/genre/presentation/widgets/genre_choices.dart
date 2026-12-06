import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../recording/domain/entities/classification.dart';
import '../../domain/entities/genre.dart';
import '../notifiers/genre_notifier.dart';

const double _gap = 10;

BigChoice genreChoice(
  AppLocalizations l10n,
  Genre genre, {
  required bool chosen,
  required VoidCallback? onTap,
  bool onCard = false,
}) {
  final name = localizedGenreShortName(l10n, genre.name, id: genre.id);
  return BigChoice.genre(
    label: name.isEmpty ? name : name[0].toUpperCase() + name.substring(1),
    sign: genreSign(genre.icon),
    chosen: chosen,
    onTap: onTap,
    onCard: onCard,
  );
}

class GenreChoices extends ConsumerWidget {
  const GenreChoices({
    super.key,
    required this.chosenId,
    required this.onChanged,
    this.classifiedOnly = false,
  });

  final String? chosenId;
  final ValueChanged<String?> onChanged;
  final bool classifiedOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final genres = [
      for (final g in ref.watch(genreNotifierProvider).genres)
        if (!classifiedOnly || g.id != kUnclassifiedGenreId) g,
    ];
    return Column(
      spacing: _gap,
      children: [
        for (var i = 0; i < genres.length; i += 4)
          BigChoiceRow(
            choices: [
              for (final g in genres.skip(i).take(4))
                genreChoice(
                  l10n,
                  g,
                  chosen: g.id == chosenId,
                  onTap: () => onChanged(g.id == chosenId ? null : g.id),
                ),
            ],
          ),
      ],
    );
  }
}

class SubcategoryChoices extends StatelessWidget {
  const SubcategoryChoices({
    super.key,
    required this.genre,
    required this.chosenId,
    required this.onChanged,
  });

  final Genre genre;
  final String? chosenId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: _gap,
      runSpacing: _gap,
      children: [
        AppFilterChoice(
          label: l10n.filters_anySubcategory,
          chosen: chosenId == null,
          onTap: () => onChanged(null),
        ),
        for (final s in genre.subcategories)
          AppFilterChoice(
            label: localizedSubcategoryName(l10n, s.name, id: s.id),
            chosen: s.id == chosenId,
            onTap: () => onChanged(s.id),
          ),
      ],
    );
  }
}
