import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/register.dart';
import '../../domain/entities/review_pendency.dart';
import '../notifiers/recording_detail_notifier.dart';
import '../save_recording/subcategory_step.dart' show SaveChoiceRow;
import 'classify_recording_dialog.dart' show ClassifyResult;
import 'ficha_step_frame.dart';

typedef SaveClassification =
    Future<RecordingMutationResult> Function(ClassifyResult);

Future<void> showCompleteFichaSteps(
  BuildContext context, {
  required LocalRecordingEntity recording,
  required String? storyteller,
  required SaveClassification onAnswer,
}) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  scrollable: false,
  builder: (_) => _CompleteFichaSteps(
    recording: recording,
    storyteller: storyteller,
    onAnswer: onAnswer,
  ),
);

enum _Ask { genre, subcategory, register }

class _CompleteFichaSteps extends ConsumerStatefulWidget {
  const _CompleteFichaSteps({
    required this.recording,
    required this.storyteller,
    required this.onAnswer,
  });

  final LocalRecordingEntity recording;
  final String? storyteller;
  final SaveClassification onAnswer;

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
  bool _saving = false;

  bool get _asksGenre => _missing.contains(MissingDetail.genre);
  bool get _asksRegister => _missing.contains(MissingDetail.register);

  @override
  void dispose() {
    _now.dispose();
    super.dispose();
  }

  int _total(Genre? chosen) =>
      (_asksGenre ? 1 : 0) +
      (_asksGenre && (chosen?.subcategories.isNotEmpty ?? true) ? 1 : 0) +
      (_asksRegister ? 1 : 0);

  Route<void> _route(_Ask ask) => MaterialPageRoute(builder: (_) => _page(ask));

  Future<void> _answer(
    BuildContext page, {
    String? genreId,
    String? subcategoryId,
    String? registerId,
    required _Ask? next,
  }) async {
    if (_saving) return;
    final now = _now.value;
    final answer = ClassifyResult(
      genreId: genreId ?? now.genreId,
      subcategoryId: genreId != null && genreId != now.genreId
          ? null
          : subcategoryId ?? now.subcategoryId,
      registerId: registerId ?? now.registerId,
      secondaryGenreId: now.secondaryGenreId,
      secondarySubcategoryId: now.secondarySubcategoryId,
      secondaryRegisterId: now.secondaryRegisterId,
    );
    _saving = true;
    final RecordingMutationResult outcome;
    try {
      outcome = await widget.onAnswer(answer);
    } finally {
      _saving = false;
    }
    final saved =
        outcome == RecordingMutationResult.success ||
        outcome == RecordingMutationResult.savedLocallyOnly;
    if (saved && mounted) _now.value = answer;
    if (!mounted || !page.mounted || !_isShowing(page)) return;
    if (!saved) {
      return showQuickNotice(
        page,
        AppLocalizations.of(page).recording_updateFailed,
        tone: QuickNoticeTone.failed,
      );
    }
    if (next == null) return Navigator.of(context).pop();
    await Navigator.of(page).push(_route(next));
  }

  bool _isShowing(BuildContext page) =>
      (ModalRoute.of(context)?.isCurrent ?? false) &&
      (ModalRoute.of(page)?.isCurrent ?? false);

  Widget _page(_Ask ask) => ValueListenableBuilder(
    valueListenable: _now,
    builder: (_, now, _) => Consumer(
      builder: (page, ref, _) {
        final l10n = AppLocalizations.of(page);
        final genres = ref.watch(genreNotifierProvider.select((s) => s.genres));
        final chosen = genres.where((g) => g.id == now.genreId).firstOrNull;
        final total = _total(chosen);
        return FichaStepFrame(
          step: switch (ask) {
            _Ask.genre => 1,
            _Ask.subcategory => 2,
            _Ask.register => total,
          },
          total: total,
          onBack: Navigator.of(page).canPop()
              ? () => Navigator.of(page).pop()
              : null,
          onClose: () => Navigator.of(context).pop(),
          recording: widget.recording,
          storyteller: widget.storyteller,
          question: switch (ask) {
            _Ask.genre => l10n.saveForm_whatGenre,
            _Ask.subcategory => l10n.saveForm_whatKind(
              chosen == null
                  ? ''
                  : localizedGenreName(
                      l10n,
                      chosen.name,
                      id: chosen.id,
                    ).toLowerCase(),
            ),
            _Ask.register => l10n.saveForm_howWasSpeech,
          },
          answers: switch (ask) {
            _Ask.genre => BigChoiceRow(
              choices: [
                for (final genre in genres)
                  if (recordingHasGenre(genre.id))
                    BigChoice.genre(
                      label: localizedGenreName(l10n, genre.name, id: genre.id),
                      sign: genreSign(genre.icon),
                      chosen: genre.id == now.genreId,
                      onTap: () => _answer(
                        page,
                        genreId: genre.id,
                        next: genre.subcategories.isNotEmpty
                            ? _Ask.subcategory
                            : _asksRegister
                            ? _Ask.register
                            : null,
                      ),
                    ),
              ],
            ),
            _Ask.subcategory => _rows([
              for (final subcategory
                  in chosen?.subcategories ?? <Subcategory>[])
                SaveChoiceRow(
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
                    page,
                    subcategoryId: subcategory.id,
                    next: _asksRegister ? _Ask.register : null,
                  ),
                ),
            ]),
            _Ask.register => _rows([
              for (final register in kRegisters)
                SaveChoiceRow(
                  name: localizedRegisterName(l10n, register.name),
                  chosen: register.id == now.registerId,
                  onTap: () =>
                      _answer(page, registerId: register.id, next: null),
                ),
            ]),
          },
        );
      },
    ),
  );

  Widget _rows(List<Widget> children) => RowGroup(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
    children: children,
  );

  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateInitialRoutes: (_, _) => [
      _route(_asksGenre ? _Ask.genre : _Ask.register),
    ],
  );
}
