import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_option.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_tick.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/register.dart';
import '../notifiers/trim_editor_notifier.dart';
import '../part_classification.dart';

const double _choiceGap = 10;
const double _inset = 18;
final double _discSlack =
    (RoundButton.minTouchTarget - RoundButtonSize.small.diameter) / 2;

class WebPartPanel extends ConsumerStatefulWidget {
  const WebPartPanel({
    super.key,
    required this.recordingId,
    required this.index,
    required this.onClose,
  });

  final String recordingId;
  final int index;
  final VoidCallback onClose;

  @override
  ConsumerState<WebPartPanel> createState() => _WebPartPanelState();
}

class _WebPartPanelState extends ConsumerState<WebPartPanel> {
  bool _toAll = false;

  TrimEditorNotifier get _notifier =>
      ref.read(trimEditorProvider(widget.recordingId).notifier);

  void _tick(bool on) => setState(() => _toAll = on);

  void _close() {
    if (_toAll) _notifier.classifyAllLike(widget.index);
    widget.onClose();
  }

  void _choose(PartClassification to) => _notifier.setSegmentTaxonomy(
    index: widget.index,
    genreId: to.genreId,
    subcategoryId: to.subcategoryId,
    registerId: to.registerId,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final genres = ref.watch(genreNotifierProvider).genres;
    final state = ref.watch(trimEditorProvider(widget.recordingId));
    final recording = state.recording!;
    final inherited = (
      genreId: recording.genreId,
      subcategoryId: recording.subcategoryId,
      registerId: recording.registerId,
    );
    final i = widget.index;
    final own = state.hasOwnClassification(i);
    final previous = i > 0 ? state.part(i - 1) : null;
    return AppTile(
      padding: EdgeInsets.symmetric(
        vertical: SpacingScale.s20,
        horizontal: _inset - _discSlack,
      ),
      child: Column(
        spacing: 18,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 14 - _discSlack,
            children: [
              RoundButton.sign(
                sign: Sign.back,
                semanticLabel: l10n.trim_backToParts,
                onPressed: _close,
                size: RoundButtonSize.small,
                tone: RoundButtonTone.onCard,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.trim_partNumber(i + 1),
                      style: text.displaySmall!.copyWith(fontSize: 30),
                    ),
                    Text(
                      '${formatClock(state.segmentStart(i))}'
                      ' – ${formatClock(state.segmentEnd(i))}',
                      style: text.bodyMedium!.copyWith(color: colors.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _discSlack),
            child: Column(
              spacing: 18,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppOption(
                  title: l10n.trim_partSameAsRecording,
                  explanation: describePart(l10n, genres, inherited),
                  selected: !own,
                  onCard: true,
                  onTap: () => _notifier.sameAsRecording(i),
                ),
                if (previous != null)
                  AppOption(
                    title: l10n.trim_sameAsPart(i),
                    explanation: describePart(l10n, genres, previous),
                    selected: own && state.part(i) == previous,
                    onCard: true,
                    onTap: () => _notifier.copyFromPrevious(i),
                  ),
                PartChoices(
                  chosen: state.part(i),
                  recording: inherited,
                  secondary: (
                    genreId: recording.secondaryGenreId,
                    subcategoryId: recording.secondarySubcategoryId,
                    registerId: recording.secondaryRegisterId,
                  ),
                  onChosen: _choose,
                ),
                Column(
                  spacing: 14,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppRule(),
                    Row(
                      spacing: SpacingScale.s12,
                      children: [
                        Expanded(
                          child: Semantics(
                            checked: _toAll,
                            label: l10n.trim_applyToAllParts,
                            onTap: () => _tick(!_toAll),
                            excludeSemantics: true,
                            child: Row(
                              spacing: SpacingScale.s12,
                              children: [
                                AppTick(
                                  marked: _toAll,
                                  onChanged: _tick,
                                  onCard: true,
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _tick(!_toAll),
                                    child: Text(
                                      l10n.trim_applyToAllParts,
                                      style: text.bodyMedium!.copyWith(
                                        color: colors.foreground,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        AppButton(
                          label: l10n.trim_partDone,
                          size: HandCutButtonSize.small,
                          onPressed: _close,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
