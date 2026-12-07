import 'dart:async';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/review_pendency.dart';
import '../notifiers/recording_detail_notifier.dart';
import '../notifiers/recording_player_notifier.dart';
import '../notifiers/storyteller_names_provider.dart';
import '../notifiers/trim_editor_notifier.dart';
import '../notifiers/trim_player_provider.dart';
import '../part_classification.dart';
import 'complete_ficha_steps.dart';

Future<void> showPartSheet(
  BuildContext context, {
  required String recordingId,
  required int index,
}) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => PartSheet(recordingId: recordingId, index: index),
);

class PartSheet extends ConsumerStatefulWidget {
  const PartSheet({super.key, required this.recordingId, required this.index});

  final String recordingId;
  final int index;

  @override
  ConsumerState<PartSheet> createState() => _PartSheetState();
}

class _PartSheetState extends ConsumerState<PartSheet> {
  late final AudioPlayer _player;
  StreamSubscription<Duration>? _untilEnd;

  @override
  void initState() {
    super.initState();
    _player = ref
        .listenManual(trimPlayerProvider(widget.recordingId), (_, _) {})
        .read();
  }

  @override
  void dispose() {
    if (_untilEnd != null) {
      unawaited(_untilEnd!.cancel());
      unawaited(_player.pause());
    }
    super.dispose();
  }

  Future<void> _listen(List<(Duration, Duration)> pieces) async {
    if (_untilEnd != null) return _stop();
    await _player.seek(pieces.first.$1);
    if (!mounted || _untilEnd != null) return;
    setState(() {
      _untilEnd = _player.positionStream.listen((at) {
        final next = pieces.where((p) => p.$2 > at).firstOrNull;
        if (next == null) return unawaited(_stop());
        if (at < next.$1) unawaited(_player.seek(next.$1));
      });
    });
    unawaited(_player.play());
  }

  Future<void> _stop() async {
    unawaited(_untilEnd?.cancel());
    if (mounted) setState(() => _untilEnd = null);
    await _player.pause();
  }

  void _takeOut() {
    final notifier = ref.read(trimEditorProvider(widget.recordingId).notifier);
    if (notifier.toggleExclude(widget.index)) {
      Navigator.of(context).pop();
    } else {
      showQuickNotice(
        context,
        AppLocalizations.of(context).trim_atLeastOneSegment,
        tone: QuickNoticeTone.failed,
      );
    }
  }

  Future<void> _classifyOtherwise() async {
    final notifier = ref.read(trimEditorProvider(widget.recordingId).notifier);
    final state = ref.read(trimEditorProvider(widget.recordingId));
    final recording = state.recording!;
    final now = state.part(widget.index);
    final storytellerId = recording.storytellerId;
    final recordingPlayer = recordingPlayerProvider(recording.id);
    final scope = ProviderScope.containerOf(context, listen: false);
    if (_untilEnd != null) unawaited(_stop());
    await showCompleteFichaSteps(
      context,
      recording: recording.copyWith(
        genreId: now.genreId,
        subcategoryId: now.subcategoryId,
        registerId: now.registerId,
      ),
      storyteller: storytellerNameOf(
        recording,
        resolved:
            ref
                .read(recordingDetailProvider(recording.id))
                .resolvedStoryteller ??
            (storytellerId == null
                ? null
                : ref.read(storytellerByIdProvider(storytellerId)).valueOrNull),
        names: ref.read(storytellerNamesProvider).valueOrNull,
      ),
      asks: const [MissingDetail.genre, MissingDetail.register],
      saveAtTheEnd: true,
      offered: (answer) => !secondaryEqualsPrimary(
        primaryRegisterId: answer.registerId,
        primaryGenreId: answer.genreId,
        primarySubcategoryId: answer.subcategoryId,
        secondaryRegisterId: recording.secondaryRegisterId,
        secondaryGenreId: recording.secondaryGenreId,
        secondarySubcategoryId: recording.secondarySubcategoryId,
      ),
      onAnswer: (answer) {
        notifier.setSegmentTaxonomy(
          index: widget.index,
          genreId: answer.genreId,
          subcategoryId: answer.subcategoryId,
          registerId: answer.registerId,
        );
        return Future.value(RecordingMutationResult.success);
      },
    );
    if (scope.exists(recordingPlayer)) {
      unawaited(scope.read(recordingPlayer.notifier).audioPlayer().pause());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(trimEditorProvider(widget.recordingId));
    final part = state.divisionParts.firstWhere((p) => p.index == widget.index);
    final start = state.totalDuration * part.start;
    final end = state.totalDuration * part.end;
    final pieces = [
      for (final k in part.kept) (state.partStart(k), state.partEnd(k)),
    ];
    final n = widget.index + 1;
    final gone = state.becomesNoRecording(part);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SpacingScale.s20,
          SpacingScale.s24,
          SpacingScale.s20,
          SpacingScale.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.trim_partNumber(n),
                      style: text.displayMedium?.copyWith(
                        fontSize: 32,
                        height: 1.1,
                      ),
                    ),
                  ),
                  RoundButton.sign(
                    sign: Sign.plus,
                    size: RoundButtonSize.small,
                    turns: 0.125,
                    tone: RoundButtonTone.onCard,
                    semanticLabel: l10n.common_close,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Row(
              spacing: 14,
              children: [
                StreamBuilder<PlayerState>(
                  stream: _player.playerStateStream,
                  builder: (_, snapshot) => RoundButton.sign(
                    sign: _untilEnd != null && (snapshot.data?.playing ?? false)
                        ? Sign.pause
                        : Sign.play,
                    semanticLabel: l10n.trim_listenPart(n),
                    size: RoundButtonSize.small,
                    tone: RoundButtonTone.onCard,
                    onPressed: gone ? null : () => unawaited(_listen(pieces)),
                  ),
                ),
                Expanded(
                  child: Column(
                    spacing: 1,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${formatClock(start)} – ${formatClock(end)}',
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l10n.trim_partSeconds(
                          part.kept
                              .fold(
                                Duration.zero,
                                (sum, k) =>
                                    sum +
                                    state.shownLength((
                                      start: k.startFraction,
                                      end: k.endFraction,
                                    )),
                              )
                              .inSeconds,
                        ),
                        style: text.bodySmall?.copyWith(
                          color: AppColors.of(context).secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              children: [
                _ClassificationRow(
                  title: l10n.trim_partSameAsRecording,
                  detail: describePart(
                    l10n,
                    ref.watch(genreNotifierProvider).genres,
                    (
                      genreId: state.recording?.genreId,
                      subcategoryId: state.recording?.subcategoryId,
                      registerId: state.recording?.registerId,
                    ),
                  ),
                  chosen: !state.hasOwnClassification(widget.index),
                  onTap: state.isSaving
                      ? null
                      : () => ref
                            .read(
                              trimEditorProvider(widget.recordingId).notifier,
                            )
                            .sameAsRecording(widget.index),
                ),
                const AppRule(),
                _ClassificationRow(
                  title: l10n.trim_partOtherClassification,
                  detail: l10n.trim_partOtherClassificationHint,
                  chosen: state.hasOwnClassification(widget.index),
                  onTap: state.isSaving
                      ? null
                      : () => unawaited(_classifyOtherwise()),
                ),
              ],
            ),
            if (!gone && state.excludedSegments.contains(widget.index))
              AppButton(
                label: l10n.common_back,
                sign: Sign.undo,
                tone: HandCutButtonTone.quietOnCard,
                size: HandCutButtonSize.band,
                onPressed: state.isSaving
                    ? null
                    : () => ref
                          .read(trimEditorProvider(widget.recordingId).notifier)
                          .toggleExclude(widget.index),
              )
            else if (!gone)
              AppWordButton(
                label: l10n.trim_partTakeOutThis,
                sign: Sign.trash,
                onPressed: state.isSaving ? null : _takeOut,
              ),
          ],
        ),
      ),
    );
  }
}

class _ClassificationRow extends StatelessWidget {
  const _ClassificationRow({
    required this.title,
    required this.detail,
    required this.chosen,
    required this.onTap,
  });

  final String title;
  final String detail;
  final bool chosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    inMutuallyExclusiveGroup: true,
    label: '$title. $detail',
    onTap: onTap,
    excludeSemantics: true,
    child: Pressable(
      onTap: onTap,
      child: AppRow(
        kind: AppRowKind.choice,
        lead: AppChoice(chosen: chosen, onChosen: onTap),
        title: title,
        detail: detail,
      ),
    ),
  );
}
