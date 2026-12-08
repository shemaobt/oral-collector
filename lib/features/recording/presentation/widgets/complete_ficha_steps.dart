import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_switch.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../genre/presentation/widgets/genre_choices.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/register.dart';
import '../../domain/entities/review_pendency.dart';
import '../notifiers/recording_detail_notifier.dart';
import '../save_recording/subcategory_step.dart' show SaveChoiceRow;
import '../save_recording/who_told_step.dart' show StorytellerChoices;
import 'ficha_step_frame.dart';

typedef SaveClassification =
    Future<RecordingMutationResult> Function(ClassifyResult);
typedef SaveStoryteller = Future<RecordingMutationResult> Function(Storyteller);
typedef SaveDescription = Future<RecordingMutationResult> Function(String);
typedef ForOthers = ({List<String> names, VoidCallback use});

enum FichaAsks { missing, all, allSavedTogether }

Future<void> showCompleteFichaSteps(
  BuildContext context, {
  required LocalRecordingEntity recording,
  required String? storyteller,
  required SaveClassification onAnswer,
  SaveStoryteller? onStoryteller,
  SaveDescription? onDescription,
  FichaAsks asks = FichaAsks.missing,
  ForOthers? others,
}) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  scrollable: false,
  builder: (_) => _CompleteFichaSteps(
    recording: recording,
    storyteller: storyteller,
    onAnswer: onAnswer,
    onStoryteller: onStoryteller,
    onDescription: onDescription,
    asks: asks,
    others: others,
  ),
);

enum _Ask { genre, subcategory, register, storyteller, description }

const double _choiceGap = 10;

typedef _Choice = ({
  String name,
  String? explanation,
  bool chosen,
  VoidCallback onTap,
});

class _CompleteFichaSteps extends ConsumerStatefulWidget {
  const _CompleteFichaSteps({
    required this.recording,
    required this.storyteller,
    required this.onAnswer,
    required this.onStoryteller,
    required this.onDescription,
    required this.asks,
    required this.others,
  });

  final LocalRecordingEntity recording;
  final String? storyteller;
  final SaveClassification onAnswer;
  final SaveStoryteller? onStoryteller;
  final SaveDescription? onDescription;
  final FichaAsks asks;
  final ForOthers? others;

  bool get askAll => asks != FichaAsks.missing;
  bool get saveAtTheEnd => asks == FichaAsks.allSavedTogether;

  @override
  ConsumerState<_CompleteFichaSteps> createState() => _StepsState();
}

class _StepsState extends ConsumerState<_CompleteFichaSteps> {
  late final _missing = whatIsMissing(widget.recording);
  late final _now = ValueNotifier(
    ClassifyResult(
      genreId: widget.recording.genreId,
      subcategoryId: widget.recording.subcategoryId,
      registerId: widget.recording.registerId,
      secondaryGenreId: widget.recording.secondaryGenreId,
      secondarySubcategoryId: widget.recording.secondarySubcategoryId,
      secondaryRegisterId: widget.recording.secondaryRegisterId,
    ),
  );
  late final _trail = [_asks(null).first];
  late final _alone = _asks(null).length == 1;
  late String? _storytellerId = widget.recording.storytellerId;
  late String? _storyteller = widget.storyteller;
  late final _about = TextEditingController(text: widget.recording.description);
  bool _tooShort = false;
  bool _saving = false;
  bool _forOthers = true;

  bool get _asksGenre =>
      widget.askAll || _missing.contains(MissingDetail.genre);
  bool get _asksRegister =>
      widget.askAll || _missing.contains(MissingDetail.register);

  @override
  void dispose() {
    _now.dispose();
    _about.dispose();
    super.dispose();
  }

  List<_Ask> _asks(Genre? chosen) => [
    if (_asksGenre) _Ask.genre,
    if (_asksGenre && (chosen?.subcategories.isNotEmpty ?? true))
      _Ask.subcategory,
    if (_asksRegister) _Ask.register,
    if (!widget.askAll &&
        widget.onStoryteller != null &&
        _missing.contains(MissingDetail.storyteller))
      _Ask.storyteller,
    if (!widget.askAll &&
        widget.onDescription != null &&
        _missing.contains(MissingDetail.description))
      _Ask.description,
  ];

  bool _onLast(List<_Ask> asks) =>
      widget.others != null && _trail.last == asks.last;

  void _leaving(bool didPop, Object? _) {
    final asks = _asks(_genre(ref.read(genreNotifierProvider).genres));
    if (didPop && _forOthers && _onLast(asks)) widget.others?.use();
  }

  Genre? _genre(List<Genre> genres) =>
      genres.where((g) => g.id == _now.value.genreId).firstOrNull;

  ClassifyResult _with(
    ClassifyResult now, {
    String? genreId,
    String? subcategoryId,
    String? registerId,
  }) => ClassifyResult(
    genreId: genreId ?? now.genreId,
    subcategoryId: genreId != null && genreId != now.genreId
        ? null
        : subcategoryId ?? now.subcategoryId,
    registerId: registerId ?? now.registerId,
    secondaryGenreId: now.secondaryGenreId,
    secondarySubcategoryId: now.secondarySubcategoryId,
    secondaryRegisterId: now.secondaryRegisterId,
  );

  bool _offered(ClassifyResult answer, {required _Ask? next}) =>
      (widget.saveAtTheEnd && next != null) ||
      !secondaryEqualsPrimary(
        primaryGenreId: answer.genreId,
        primarySubcategoryId: answer.subcategoryId,
        primaryRegisterId: answer.registerId,
        secondaryGenreId: answer.secondaryGenreId,
        secondarySubcategoryId: answer.secondarySubcategoryId,
        secondaryRegisterId: answer.secondaryRegisterId,
      );

  _Ask? _after(_Ask asked, Genre? genre) {
    final asks = _asks(genre);
    final next = asks.indexOf(asked) + 1;
    return next < asks.length ? asks[next] : null;
  }

  Future<void> _answer(
    _Ask asked, {
    String? genreId,
    String? subcategoryId,
    String? registerId,
    required _Ask? next,
  }) async {
    final answer = _with(
      _now.value,
      genreId: genreId,
      subcategoryId: subcategoryId,
      registerId: registerId,
    );
    if (widget.saveAtTheEnd && next != null) {
      _now.value = answer;
      return setState(() => _trail.add(next));
    }
    await _save(
      asked,
      () => widget.onAnswer(answer),
      () => _now.value = answer,
    );
  }

  Future<void> _save(
    _Ask asked,
    Future<RecordingMutationResult> Function() save,
    VoidCallback keep,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    final RecordingMutationResult outcome;
    try {
      outcome = await save();
    } finally {
      _saving = false;
      if (mounted) setState(() {});
    }
    final saved =
        outcome == RecordingMutationResult.success ||
        outcome == RecordingMutationResult.savedLocallyOnly;
    if (saved && mounted) keep();
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    if (!saved) {
      final l10n = AppLocalizations.of(context);
      return showQuickNotice(
        context,
        outcome == RecordingMutationResult.forbidden
            ? l10n.recording_updateNoPermission
            : l10n.recording_updateFailed,
        tone: QuickNoticeTone.failed,
      );
    }
    final asks = _asks(_genre(ref.read(genreNotifierProvider).genres));
    final next = asks.indexOf(asked) + 1;
    if (next == asks.length) return Navigator.of(context).pop();
    setState(() => _trail.add(asks[next]));
  }

  Future<void> _describe() async {
    final about = _about.text.trim();
    if (!isDescriptionSufficient(about)) {
      return setState(() => _tooShort = true);
    }
    await _save(_Ask.description, () => widget.onDescription!(about), () {});
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: _leaving,
    child: ValueListenableBuilder(
      valueListenable: _now,
      builder: (_, now, _) => Consumer(
        builder: (context, ref, _) {
          final ask = _trail.last;
          final l10n = AppLocalizations.of(context);
          final genres = ref.watch(
            genreNotifierProvider.select((s) => s.genres),
          );
          final chosen = _genre(genres);
          final asks = _asks(chosen);
          return FichaStepFrame(
            busy: _saving,
            alone: _alone,
            step: asks.indexOf(ask) + 1,
            total: asks.length,
            onBack: _trail.length > 1
                ? () => setState(_trail.removeLast)
                : null,
            onClose: () => Navigator.of(context).pop(),
            recording: widget.recording,
            storyteller: _storyteller,
            question: switch (ask) {
              _Ask.genre => l10n.saveForm_whatGenre,
              _Ask.subcategory => l10n.saveForm_whatKind(
                chosen == null
                    ? ''
                    : localizedGenreShortName(l10n, chosen.name, id: chosen.id),
              ),
              _Ask.register => l10n.saveForm_howWasSpeech,
              _Ask.storyteller => l10n.saveForm_whoTold,
              _Ask.description => l10n.saveForm_whatAboutRecording,
            },
            answers: _withOthersRow(l10n, last: _onLast(asks), switch (ask) {
              _Ask.genre => BigChoiceRow(
                choices: [
                  for (final genre in genres)
                    if (recordingHasGenre(genre.id) &&
                        _offered(
                          _with(now, genreId: genre.id),
                          next: _after(ask, genre),
                        ))
                      genreChoice(
                        l10n,
                        genre,
                        chosen: genre.id == now.genreId,
                        onTap: () => _answer(
                          ask,
                          genreId: genre.id,
                          next: _after(ask, genre),
                        ),
                      ),
                ],
              ),
              _Ask.subcategory => _choices(context, [
                for (final subcategory
                    in chosen?.subcategories ?? <Subcategory>[])
                  if (_offered(
                    _with(now, subcategoryId: subcategory.id),
                    next: _after(ask, chosen),
                  ))
                    (
                      name: localizedSubcategoryName(
                        l10n,
                        subcategory.name,
                        id: subcategory.id,
                      ),
                      explanation: localizedSubcategoryDescription(
                        l10n,
                        subcategory.name,
                      ),
                      chosen: subcategory.id == now.subcategoryId,
                      onTap: () => _answer(
                        ask,
                        subcategoryId: subcategory.id,
                        next: _after(ask, chosen),
                      ),
                    ),
              ]),
              _Ask.register => _choices(context, [
                for (final register in kRegisters)
                  if (_offered(
                    _with(now, registerId: register.id),
                    next: _after(ask, chosen),
                  ))
                    (
                      name: localizedRegisterName(l10n, register.name),
                      explanation: null,
                      chosen: register.id == now.registerId,
                      onTap: () => _answer(
                        ask,
                        registerId: register.id,
                        next: _after(ask, chosen),
                      ),
                    ),
              ]),
              _Ask.storyteller => StorytellerChoices(
                projectId: widget.recording.projectId,
                chosenId: _storytellerId,
                onChosen: (storyteller) => _save(
                  ask,
                  () => widget.onStoryteller!(storyteller),
                  () => setState(() {
                    _storytellerId = storyteller.id;
                    _storyteller = storyteller.name;
                  }),
                ),
              ),
              _Ask.description => _aboutAnswer(l10n),
            }),
          );
        },
      ),
    ),
  );

  Widget _withOthersRow(
    AppLocalizations l10n,
    Widget answers, {
    required bool last,
  }) {
    if (!last) return answers;
    final others = widget.others!.names;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        answers,
        RowGroup(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 18),
          children: [
            MergeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => setState(() => _forOthers = !_forOthers),
                child: AppRow(
                  kind: AppRowKind.status,
                  title: l10n.recording_useFichaForOthers(others.length),
                  detail: others.length == 1
                      ? others.single
                      : l10n.common_andList(
                          others.take(others.length - 1).join(', '),
                          others.last,
                        ),
                  state: AppSwitch(
                    on: _forOthers,
                    onChanged: (on) => setState(() => _forOthers = on),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _aboutAnswer(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      AppField(
        controller: _about,
        onCard: true,
        hint: l10n.saveForm_aboutExample,
        minLines: 4,
        maxLines: 6,
        lineHeight: 22 / 17,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        errorText: _tooShort ? l10n.recording_descriptionTooShortToSend : null,
        errorGap: 6,
        errorMaxLines: 3,
        onChanged: (_) {
          if (_tooShort) setState(() => _tooShort = false);
        },
      ),
      Row(
        spacing: 12,
        children: [
          AppButton(
            label: l10n.saveForm_later,
            tone: HandCutButtonTone.quietOnCard,
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: AppButton(label: l10n.common_save, onPressed: _describe),
          ),
        ],
      ),
    ],
  );

  Widget _choices(BuildContext context, List<_Choice> choices) {
    if (AppWindow.contains(context)) {
      return Wrap(
        spacing: _choiceGap,
        runSpacing: _choiceGap - filterChoiceTouchSlack,
        children: [
          for (final choice in choices)
            AppFilterChoice(
              label: choice.name,
              chosen: choice.chosen,
              onCard: true,
              onTap: choice.onTap,
            ),
        ],
      );
    }
    return RowGroup(
      card: false,
      children: [
        for (final choice in choices)
          SaveChoiceRow(
            name: choice.name,
            explanation: choice.explanation,
            chosen: choice.chosen,
            onTap: choice.onTap,
          ),
      ],
    );
  }
}
