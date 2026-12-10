import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../genre/presentation/widgets/genre_choices.dart';
import '../../domain/entities/register.dart';
import 'save_recording_notifier.dart';

const double _choiceGap = 10;

class WebClassification extends ConsumerWidget {
  const WebClassification({super.key, required this.target});

  final SaveRecordingTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = saveRecordingProvider(target);
    final (:genreId, :subcategoryId, :registerId) = ref.watch(
      provider.select(
        (s) => (
          genreId: s.genreId,
          subcategoryId: s.subcategoryId,
          registerId: s.registerId,
        ),
      ),
    );
    final notifier = ref.read(provider.notifier);
    final genre = ref
        .watch(genreNotifierProvider)
        .genres
        .where((g) => g.id == genreId)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        AppLabelled(
          label: l10n.saveForm_genre,
          gap: SpacingScale.s12,
          child: GenreChoices(
            classifiedOnly: true,
            chosenId: genreId,
            onChanged: notifier.chooseGenre,
          ),
        ),
        if (genre != null && genre.subcategories.isNotEmpty)
          AppLabelled(
            label: l10n.saveForm_subcategoryOf(
              localizedGenreName(l10n, genre.name, id: genre.id),
            ),
            gap: SpacingScale.s12,
            child: _WhiteChoices(
              names: {
                for (final s in genre.subcategories)
                  s.id: localizedSubcategoryName(l10n, s.name, id: s.id),
              },
              chosenId: subcategoryId,
              onChanged: notifier.chooseSubcategory,
            ),
          ),
        AppLabelled(
          label: l10n.saveForm_speech,
          gap: SpacingScale.s12,
          child: _WhiteChoices(
            names: {
              for (final r in kRegisters)
                r.id: localizedRegisterName(l10n, r.name),
            },
            chosenId: registerId,
            onChanged: notifier.chooseRegister,
          ),
        ),
        Text(
          l10n.saveForm_incompleteNote,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            color: AppColors.of(context).secondary,
          ),
        ),
      ],
    );
  }
}

class _WhiteChoices extends StatelessWidget {
  const _WhiteChoices({
    required this.names,
    required this.chosenId,
    required this.onChanged,
  });

  final Map<String, String> names;
  final String? chosenId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: _choiceGap,
    runSpacing: _choiceGap - filterChoiceTouchSlack,
    children: [
      for (final MapEntry(key: id, value: name) in names.entries)
        AppFilterChoice(
          label: name,
          chosen: id == chosenId,
          onTap: () => onChanged(id == chosenId ? null : id),
        ),
    ],
  );
}
