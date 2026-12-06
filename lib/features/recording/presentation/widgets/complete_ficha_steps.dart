import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/row_group.dart';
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

enum _Ask { register }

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

  bool get _asksRegister => _missing.contains(MissingDetail.register);

  @override
  void dispose() {
    _now.dispose();
    super.dispose();
  }

  int _total() => _asksRegister ? 1 : 0;

  Route<void> _route(_Ask ask) => MaterialPageRoute(builder: (_) => _page(ask));

  Future<void> _answer(
    BuildContext page, {
    String? registerId,
    required _Ask? next,
  }) async {
    if (_saving) return;
    final now = _now.value;
    final answer = ClassifyResult(
      genreId: now.genreId,
      subcategoryId: now.subcategoryId,
      registerId: registerId ?? now.registerId,
      secondaryGenreId: now.secondaryGenreId,
      secondarySubcategoryId: now.secondarySubcategoryId,
      secondaryRegisterId: now.secondaryRegisterId,
    );
    _saving = true;
    final outcome = await widget.onAnswer(answer);
    _saving = false;
    if (!mounted || !page.mounted) return;
    if (outcome != RecordingMutationResult.success &&
        outcome != RecordingMutationResult.savedLocallyOnly) {
      return showQuickNotice(
        page,
        AppLocalizations.of(page).recording_updateFailed,
        tone: QuickNoticeTone.failed,
      );
    }
    _now.value = answer;
    if (next == null) return Navigator.of(context).pop();
    await Navigator.of(page).push(_route(next));
  }

  Widget _page(_Ask ask) => ValueListenableBuilder(
    valueListenable: _now,
    builder: (_, now, _) => Consumer(
      builder: (page, ref, _) {
        final l10n = AppLocalizations.of(page);
        final total = _total();
        return FichaStepFrame(
          step: switch (ask) {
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
            _Ask.register => l10n.saveForm_howWasSpeech,
          },
          answers: switch (ask) {
            _Ask.register => _rows([
              for (final register in kRegisters)
                SaveChoiceRow(
                  name: localizedRegisterName(l10n, register.name),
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
  Widget build(BuildContext context) =>
      Navigator(onGenerateInitialRoutes: (_, _) => [_route(_Ask.register)]);
}
