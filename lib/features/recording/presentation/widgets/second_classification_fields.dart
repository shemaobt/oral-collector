import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_option.dart';
import '../../../../shared/widgets/app_pick_field.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/register.dart';
import 'secondary_classification_fields.dart' show SecondaryValues;

const double _gap = 10;
const double _optionsWidth = 480;

typedef _Options = List<({String id, String name})>;

class SecondClassificationFields extends ConsumerWidget {
  const SecondClassificationFields({
    super.key,
    required this.recording,
    required this.value,
    required this.onChanged,
  });

  final LocalRecordingEntity recording;
  final SecondaryValues value;
  final ValueChanged<SecondaryValues> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final r = recording;
    final SecondaryValues(:genreId, :subcategoryId, :registerId) = value;
    final genres = ref.watch(genreNotifierProvider).genres;
    final sameGenre = genreId == r.genreId;
    final sameKind = subcategoryId == r.subcategoryId;
    final sameWay = registerId == r.registerId;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        _Field(
          heading: l10n.saveForm_genre,
          placeholder: l10n.recording_selectGenre,
          options: [
            for (final genre in genres)
              if (genre.id != kUnclassifiedGenreId &&
                  !(sameKind && sameWay && genre.id == r.genreId))
                (
                  id: genre.id,
                  name: localizedGenreName(l10n, genre.name, id: genre.id),
                ),
          ],
          chosen: genreId,
          onPicked: (id) => onChanged(
            SecondaryValues(
              genreId: id,
              subcategoryId: id == genreId ? subcategoryId : null,
              registerId: registerId,
            ),
          ),
        ),
        _Field(
          heading: l10n.recording_secondSubcategory,
          placeholder: l10n.import_selectSubcategory,
          options: [
            for (final genre in genres.where((g) => g.id == genreId))
              for (final kind in genre.subcategories)
                if (!(sameGenre && sameWay && kind.id == r.subcategoryId))
                  (
                    id: kind.id,
                    name: localizedSubcategoryName(
                      l10n,
                      kind.name,
                      id: kind.id,
                    ),
                  ),
          ],
          chosen: subcategoryId,
          onPicked: (id) => onChanged(
            SecondaryValues(
              genreId: genreId,
              subcategoryId: id,
              registerId: registerId,
            ),
          ),
        ),
        _Field(
          heading: l10n.saveForm_speech,
          placeholder: l10n.classify_selectRegister,
          options: [
            for (final way in kRegisters)
              if (!(sameGenre && sameKind && way.id == r.registerId))
                (id: way.id, name: localizedRegisterName(l10n, way.name)),
          ],
          chosen: registerId,
          onPicked: (id) => onChanged(
            SecondaryValues(
              genreId: genreId,
              subcategoryId: subcategoryId,
              registerId: id,
            ),
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.heading,
    required this.placeholder,
    required this.options,
    required this.chosen,
    required this.onPicked,
  });

  final String heading;
  final String placeholder;
  final _Options options;
  final String? chosen;
  final ValueChanged<String> onPicked;

  Future<void> _pick(BuildContext context) async {
    final id = await showAppChoiceSheet<String>(
      context: context,
      windowWidth: _optionsWidth,
      scrollable: true,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          Text(heading, style: Theme.of(sheet).textTheme.titleMedium),
          for (final option in options)
            AppOption(
              title: option.name,
              selected: option.id == chosen,
              onCard: true,
              onTap: () => Navigator.of(sheet).pop(option.id),
            ),
        ],
      ),
    );
    if (id != null && context.mounted) onPicked(id);
  }

  @override
  Widget build(BuildContext context) => AppLabelled(
    label: heading,
    spoken: false,
    child: AppPickField(
      placeholder: placeholder,
      value: options.where((o) => o.id == chosen).firstOrNull?.name,
      onCard: true,
      onTap: options.isEmpty ? null : () => _pick(context),
    ),
  );
}
