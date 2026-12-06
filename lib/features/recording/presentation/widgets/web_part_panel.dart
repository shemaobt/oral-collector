import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/register.dart';
import '../part_classification.dart';

const double _choiceGap = 10;

class PartChoices extends ConsumerWidget {
  const PartChoices({
    super.key,
    required this.chosen,
    required this.recording,
    required this.secondary,
    required this.onChosen,
  });

  final PartClassification chosen;
  final PartClassification recording;
  final PartClassification secondary;
  final ValueChanged<PartClassification> onChosen;

  bool _offered(PartClassification next) => !secondaryEqualsPrimary(
    primaryGenreId: next.genreId ?? recording.genreId,
    primarySubcategoryId: next.subcategoryId ?? recording.subcategoryId,
    primaryRegisterId: next.registerId ?? recording.registerId,
    secondaryGenreId: secondary.genreId,
    secondarySubcategoryId: secondary.subcategoryId,
    secondaryRegisterId: secondary.registerId,
  );

  PartClassification _withGenre(String id) => id == chosen.genreId
      ? chosen
      : (genreId: id, subcategoryId: null, registerId: chosen.registerId);

  PartClassification _withSubcategory(String id) => (
    genreId: chosen.genreId,
    subcategoryId: id,
    registerId: chosen.registerId,
  );

  PartClassification _withRegister(String id) => (
    genreId: chosen.genreId,
    subcategoryId: chosen.subcategoryId,
    registerId: id,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final genres = [
      for (final g in ref.watch(genreNotifierProvider).genres)
        if (g.id != kUnclassifiedGenreId && _offered(_withGenre(g.id))) g,
    ];
    final genre = genres.where((g) => g.id == chosen.genreId).firstOrNull;
    return Column(
      spacing: 18,
      children: [
        AppLabelled(
          label: l10n.saveForm_genre,
          child: Column(
            spacing: _choiceGap,
            children: [
              for (var i = 0; i < genres.length; i += 4)
                BigChoiceRow(
                  choices: [
                    for (final g in genres.skip(i).take(4))
                      BigChoice.genre(
                        label: localizedGenreName(l10n, g.name, id: g.id),
                        sign: genreSign(g.icon),
                        chosen: g.id == chosen.genreId,
                        onTap: () => onChosen(_withGenre(g.id)),
                        onCard: true,
                      ),
                  ],
                ),
            ],
          ),
        ),
        if (genre != null && genre.subcategories.isNotEmpty)
          AppLabelled(
            label: l10n.moveCategory_subcategory,
            child: _Choices(
              names: {
                for (final s in genre.subcategories)
                  if (_offered(_withSubcategory(s.id)))
                    s.id: localizedSubcategoryName(l10n, s.name, id: s.id),
              },
              chosenId: chosen.subcategoryId,
              onChosen: (id) => onChosen(_withSubcategory(id)),
            ),
          ),
        AppLabelled(
          label: l10n.saveForm_speech,
          child: _Choices(
            names: {
              for (final r in kRegisters)
                if (_offered(_withRegister(r.id)))
                  r.id: localizedRegisterName(l10n, r.name),
            },
            chosenId: chosen.registerId,
            onChosen: (id) => onChosen(_withRegister(id)),
          ),
        ),
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.names,
    required this.chosenId,
    required this.onChosen,
  });

  final Map<String, String> names;
  final String? chosenId;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: _choiceGap,
    runSpacing: _choiceGap - filterChoiceTouchSlack,
    children: [
      for (final MapEntry(key: id, value: name) in names.entries)
        AppFilterChoice(
          label: name,
          chosen: id == chosenId,
          onCard: true,
          onTap: () => onChosen(id),
        ),
    ],
  );
}
