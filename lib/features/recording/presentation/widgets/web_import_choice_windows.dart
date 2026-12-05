import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_helpers.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/status_banner.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../genre/presentation/widgets/genre_choices.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../../storyteller/presentation/widgets/storyteller_picker.dart';
import '../../../storyteller/presentation/widgets/storyteller_picker_sheet.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../domain/entities/register.dart';

const double _windowWidth = 480;
const double _gap = 10;

typedef ImportGenre = ({String? genreId, String? subcategoryId});
typedef ImportSpeech = ({String? registerId});
typedef ImportTeller = ({Storyteller? storyteller});

class _TellerLater {
  const _TellerLater();
}

Future<ImportGenre?> showImportGenreWindow(
  BuildContext context,
  ImportGenre current,
) => _open(context, (_) => _GenreWindow(current));

Future<ImportSpeech?> showImportSpeechWindow(
  BuildContext context,
  ImportSpeech current,
) => _open(context, (_) => _SpeechWindow(current));

Future<ImportTeller?> showImportStorytellerWindow(
  BuildContext context, {
  required String projectId,
  String? chosenId,
}) async {
  var later = false;
  final storyteller = await chooseStorytellerOrAdd(
    context,
    projectId: projectId,
    choose: () async {
      final result = await _open<Object>(
        context,
        (_) => _StorytellerWindow(projectId: projectId, chosenId: chosenId),
      );
      later = result is _TellerLater;
      return later ? null : result;
    },
  );
  return later || storyteller != null ? (storyteller: storyteller) : null;
}

Future<T?> _open<T>(BuildContext context, WidgetBuilder builder) =>
    showAppChoiceSheet<T>(
      context: context,
      windowWidth: _windowWidth,
      builder: builder,
    );

class _Frame extends StatelessWidget {
  const _Frame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: AppWindow.contains(context)
            ? EdgeInsets.zero
            : const EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                SpacingScale.s16,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineLarge?.copyWith(fontSize: 30),
                  ),
                ),
                RoundButton.sign(
                  sign: Sign.plus,
                  turns: 0.125,
                  size: RoundButtonSize.small,
                  tone: RoundButtonTone.onCard,
                  semanticLabel: AppLocalizations.of(context).common_close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.later, this.done});

  final Object later;
  final Object? done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: _gap),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: _gap,
        runSpacing: _gap,
        children: [
          AppButton(
            label: l10n.import_chooseLater,
            size: HandCutButtonSize.small,
            tone: HandCutButtonTone.quietOnCard,
            onPressed: () => Navigator.of(context).pop(later),
          ),
          if (done != null)
            AppButton(
              label: l10n.import_done,
              size: HandCutButtonSize.small,
              onPressed: () => Navigator.of(context).pop(done),
            ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({
    required this.labels,
    required this.chosenId,
    required this.onChosen,
  });

  final Map<String, String> labels;
  final String? chosenId;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: _gap,
    runSpacing: _gap,
    children: [
      for (final MapEntry(:key, :value) in labels.entries)
        AppFilterChoice(
          label: value,
          chosen: key == chosenId,
          onCard: true,
          onTap: () => onChosen(key),
        ),
    ],
  );
}

class _GenreWindow extends ConsumerStatefulWidget {
  const _GenreWindow(this.current);

  final ImportGenre current;

  @override
  ConsumerState<_GenreWindow> createState() => _GenreWindowState();
}

class _GenreWindowState extends ConsumerState<_GenreWindow> {
  late ImportGenre _chosen = widget.current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final genre = ref
        .watch(genreNotifierProvider)
        .genres
        .where((g) => g.id == _chosen.genreId)
        .firstOrNull;
    return _Frame(
      title: l10n.moveCategory_genre,
      children: [
        AppLabelled(
          label: l10n.moveCategory_genre,
          child: GenreChoices(
            classifiedOnly: true,
            chosenId: _chosen.genreId,
            onChanged: (id) =>
                setState(() => _chosen = (genreId: id, subcategoryId: null)),
          ),
        ),
        if (genre != null && genre.subcategories.isNotEmpty)
          AppLabelled(
            label: l10n.moveCategory_subcategory,
            child: _Chips(
              labels: {
                for (final s in genre.subcategories)
                  s.id: localizedSubcategoryName(l10n, s.name, id: s.id),
              },
              chosenId: _chosen.subcategoryId,
              onChosen: (id) => setState(
                () => _chosen = (genreId: genre.id, subcategoryId: id),
              ),
            ),
          ),
        Text(
          l10n.import_withoutGenre,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            color: AppColors.of(context).secondary,
          ),
        ),
        _Actions(
          later: const (genreId: null, subcategoryId: null),
          done: _chosen,
        ),
      ],
    );
  }
}

class _SpeechWindow extends StatefulWidget {
  const _SpeechWindow(this.current);

  final ImportSpeech current;

  @override
  State<_SpeechWindow> createState() => _SpeechWindowState();
}

class _SpeechWindowState extends State<_SpeechWindow> {
  late ImportSpeech _chosen = widget.current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Frame(
      title: l10n.import_speechField,
      children: [
        _Chips(
          labels: {
            for (final r in kRegisters)
              r.id: localizedRegisterName(l10n, r.name),
          },
          chosenId: _chosen.registerId,
          onChosen: (id) => setState(() => _chosen = (registerId: id)),
        ),
        _Actions(later: const (registerId: null), done: _chosen),
      ],
    );
  }
}

class _StorytellerWindow extends ConsumerStatefulWidget {
  const _StorytellerWindow({required this.projectId, required this.chosenId});

  final String projectId;
  final String? chosenId;

  @override
  ConsumerState<_StorytellerWindow> createState() => _StorytellerWindowState();
}

class _StorytellerWindowState extends ConsumerState<_StorytellerWindow> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_fetch);
  }

  void _fetch() {
    if (!mounted) return;
    ref
        .read(projectStorytellersNotifierProvider.notifier)
        .fetch(widget.projectId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(projectStorytellersNotifierProvider);
    final tellers = [
      for (final s in state.storytellers)
        if (s.projectId == widget.projectId) s,
    ];
    final online = ref.watch(syncNotifierProvider.select((s) => s.isOnline));
    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (was, isOnline) {
      if (isOnline && was == false) _fetch();
    });
    return _Frame(
      title: l10n.saveForm_whoTold,
      children: [
        if (state.isLoading && tellers.isEmpty)
          const StillRows()
        else if (tellers.isEmpty && (!online || state.error != null)) ...[
          StatusBanner(
            sign: online ? Sign.info : Sign.offline,
            text: online
                ? friendlyErrorFor(state.error!, l10n)
                : l10n.storyteller_offlineNoCache,
            margin: EdgeInsets.zero,
          ),
          if (online)
            AppButton(
              label: l10n.common_retry,
              sign: Sign.again,
              size: HandCutButtonSize.small,
              tone: HandCutButtonTone.quietOnCard,
              onPressed: _fetch,
            ),
        ] else
          Column(
            children: [
              for (final s in tellers) ...[
                _TellerRow(
                  storyteller: s,
                  chosen: s.id == widget.chosenId,
                  onTap: () => Navigator.of(context).pop(s),
                ),
                const AppRule(),
              ],
            ],
          ),
        AppButton(
          label: l10n.storyteller_newOne,
          sign: Sign.plus,
          tone: HandCutButtonTone.quietOnCard,
          onPressed: () =>
              Navigator.of(context).pop(const NewStorytellerRequest()),
        ),
        const _Actions(later: _TellerLater()),
      ],
    );
  }
}

class _TellerRow extends StatelessWidget {
  const _TellerRow({
    required this.storyteller,
    required this.chosen,
    required this.onTap,
  });

  final Storyteller storyteller;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = storyteller.location;
    final age = storyteller.age;
    final meta = [
      if (place != null && place.isNotEmpty) place,
      if (age != null) l10n.storyteller_ageYearsShort(age),
    ].join(' · ');
    return Semantics(
      checked: chosen,
      inMutuallyExclusiveGroup: true,
      label: meta.isEmpty ? storyteller.name : '${storyteller.name}, $meta',
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: AppRow(
          kind: AppRowKind.choice,
          lead: AppChoice(chosen: chosen, onChosen: onTap),
          title: storyteller.name,
          detail: meta.isEmpty ? null : meta,
        ),
      ),
    );
  }
}
