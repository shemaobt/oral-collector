import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_switch.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../genre/presentation/widgets/genre_choices.dart';
import '../../../project/presentation/notifiers/member_notifier.dart';
import '../../../project/presentation/widgets/member_pick_field.dart';
import '../../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../../storyteller/presentation/widgets/recent_storyteller_choices.dart';
import '../../domain/entities/recording_filter.dart';
import '../notifiers/recordings_list_notifier.dart';

class RecordingsFilterSheet extends ConsumerStatefulWidget {
  const RecordingsFilterSheet({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<RecordingsFilterSheet> createState() =>
      _RecordingsFilterSheetState();
}

class _RecordingsFilterSheetState extends ConsumerState<RecordingsFilterSheet> {
  String? _genreId;
  String? _subcategoryId;
  String? _storytellerId;
  String? _userId;
  bool _onlyNeedsCleaning = false;

  RecordingFilter get _draft => (
    genreId: _genreId,
    subcategoryId: _subcategoryId,
    storytellerId: _storytellerId,
    userId: _userId,
    onlyNeedsCleaning: _onlyNeedsCleaning,
  );

  void _load(RecordingFilter filter) {
    _genreId = filter.genreId;
    _subcategoryId = filter.subcategoryId;
    _storytellerId = filter.storytellerId;
    _userId = filter.userId;
    _onlyNeedsCleaning = filter.onlyNeedsCleaning;
  }

  @override
  void initState() {
    super.initState();
    _load(ref.read(recordingsListNotifierProvider).filter);
    Future.microtask(() {
      ref
          .read(projectStorytellersNotifierProvider.notifier)
          .fetch(widget.projectId);
      ref.read(memberNotifierProvider.notifier).fetchMembers(widget.projectId);
      _preview();
    });
  }

  void _preview() =>
      ref.read(recordingsListNotifierProvider.notifier).previewFilter(_draft);

  void _choose(VoidCallback change) {
    setState(change);
    _preview();
  }

  Future<void> _apply() async {
    Navigator.of(context).pop();
    await ref.read(recordingsListNotifierProvider.notifier).applyFilter(_draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final window = AppWindow.contains(context);
    final count = ref.watch(
      recordingsListNotifierProvider.select((s) => s.previewCount),
    );
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: window ? 0 : SpacingScale.s20),
      child: Padding(
        padding: window
            ? EdgeInsets.zero
            : const EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                0,
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: window ? 14 : 22,
          children: [
            _Title(title: l10n.filters_sheetTitle),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 22,
                  children: [
                    ..._genreParts(l10n),
                    _Part(
                      title: l10n.filters_sectionStoryteller,
                      child: RecentStorytellerChoices(
                        projectId: widget.projectId,
                        chosenId: _storytellerId,
                        onChanged: (id) => _choose(() => _storytellerId = id),
                      ),
                    ),
                    _Part(
                      title: l10n.filters_sectionUser,
                      child: MemberPickField(
                        projectId: widget.projectId,
                        placeholder: l10n.filters_anyone,
                        chosenUserId: _userId,
                        onChanged: (id) => _choose(() => _userId = id),
                      ),
                    ),
                    _cleaningRow(l10n),
                  ],
                ),
              ),
            ),
            _footer(l10n, count, window),
          ],
        ),
      ),
    );
  }

  Widget _footer(AppLocalizations l10n, int? count, bool window) {
    final size = window ? HandCutButtonSize.small : HandCutButtonSize.regular;
    final show = AppButton(
      label: count == null ? l10n.filters_showAny : l10n.filters_show(count),
      size: size,
      onPressed: _apply,
    );
    return Padding(
      padding: EdgeInsets.only(top: window ? 6 : SpacingScale.s12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: window ? 10 : SpacingScale.s12,
        children: [
          AppButton(
            label: l10n.common_clear,
            tone: HandCutButtonTone.quietOnCard,
            size: size,
            onPressed: () => _choose(() => _load(noRecordingFilter)),
          ),
          if (window) Flexible(child: show) else Expanded(child: show),
        ],
      ),
    );
  }

  List<Widget> _genreParts(AppLocalizations l10n) {
    final genre = ref
        .watch(genreNotifierProvider)
        .genres
        .where((g) => g.id == _genreId)
        .firstOrNull;
    return [
      _Part(
        title: l10n.filters_sectionGenre,
        child: GenreChoices(
          chosenId: _genreId,
          onChanged: (id) => _choose(() {
            _genreId = id;
            _subcategoryId = null;
          }),
        ),
      ),
      if (genre != null)
        _Part(
          title: l10n.filters_subcategoryOf(
            localizedGenreName(l10n, genre.name, id: genre.id),
          ),
          child: SubcategoryChoices(
            genre: genre,
            chosenId: _subcategoryId,
            onChanged: (id) => _choose(() => _subcategoryId = id),
          ),
        ),
    ];
  }

  Widget _cleaningRow(AppLocalizations l10n) {
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            spacing: SpacingScale.s12,
            children: [
              Expanded(child: Text(l10n.filters_onlyNeedsCleaning)),
              AppSwitch(
                on: _onlyNeedsCleaning,
                onChanged: (on) => _choose(() => _onlyNeedsCleaning = on),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final window = AppWindow.contains(context);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: window ? 48 : 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: window ? 30 : 32,
                height: 1.1,
              ),
            ),
          ),
          RoundButton.sign(
            sign: Sign.plus,
            size: RoundButtonSize.small,
            turns: 0.125,
            tone: RoundButtonTone.onCard,
            semanticLabel: AppLocalizations.of(context).common_close,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.of(context).secondary,
          ),
        ),
        child,
      ],
    );
  }
}
