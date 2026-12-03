import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/screen_foot.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../exclude_range_draft.dart';
import '../excluded_range.dart';
import '../notifiers/recording_detail_notifier.dart';
import '../notifiers/storyteller_names_provider.dart';
import 'cut_wave_card.dart';

class CutPhoneBody extends ConsumerWidget {
  const CutPhoneBody({
    super.key,
    required this.recording,
    required this.total,
    required this.position,
    required this.playing,
    required this.bars,
    required this.playheadFraction,
    required this.volume,
    required this.onLeave,
    required this.onToggle,
    required this.onSeek,
    required this.onSave,
    required this.start,
    required this.end,
    required this.kept,
    required this.onStartChanged,
    required this.onEndChanged,
    this.marking,
    this.markedLength = Duration.zero,
    this.onMarkingChanged,
    this.takenOut = const [],
    this.onTakeOut,
    this.onCancelMarking,
    this.onConfirmMarking,
    this.onBringBack,
  });

  final LocalRecordingEntity recording;
  final Duration total;
  final Duration position;
  final bool playing;
  final List<double> bars;
  final double playheadFraction;
  final Widget volume;
  final VoidCallback onLeave;
  final VoidCallback onToggle;
  final ValueChanged<double> onSeek;
  final VoidCallback? onSave;
  final double start;
  final double end;
  final Duration kept;
  final ValueChanged<double> onStartChanged;
  final ValueChanged<double> onEndChanged;
  final ExcludeRangeDraft? marking;
  final Duration markedLength;
  final ValueChanged<ExcludeRangeDraft>? onMarkingChanged;
  final List<ExcludedRange> takenOut;
  final VoidCallback? onTakeOut;
  final VoidCallback? onCancelMarking;
  final VoidCallback? onConfirmMarking;
  final ValueChanged<ExcludedRange>? onBringBack;

  Duration _at(double fraction) =>
      Duration(milliseconds: (fraction * total.inMilliseconds).round());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final storyteller = storytellerNameOf(
      recording,
      resolved: ref.watch(
        recordingDetailProvider(
          recording.id,
        ).select((s) => s.resolvedStoryteller),
      ),
      names: ref.watch(storytellerNamesProvider).valueOrNull,
    );
    final name = recording.title?.trim() ?? '';
    final totalClock = formatClock(total);
    final muted = text.bodyMedium!.copyWith(
      fontSize: 13,
      color: colors.secondary,
    );
    final time = text.bodyLarge!.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            child: Column(
              spacing: 18,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    spacing: 18,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        spacing: 14,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: RoundButton.sign(
                              sign: Sign.plus,
                              turns: 0.125,
                              semanticLabel: l10n.common_close,
                              onPressed: onLeave,
                              size: RoundButtonSize.small,
                              tone: RoundButtonTone.resting,
                            ),
                          ),
                          Text(
                            l10n.trim_cutTitle,
                            style: text.displayMedium!.copyWith(
                              color: colors.foreground,
                            ),
                          ),
                          Column(
                            spacing: 4,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty
                                    ? formatDayAndTime(
                                        recording.recordedAt,
                                        locale,
                                      )
                                    : name,
                                style: time,
                              ),
                              Text(
                                '${storyteller ?? l10n.recordings_noStoryteller}'
                                ' · $totalClock · ${l10n.trim_recordedOn(formatDayAndMonth(recording.recordedAt, locale))}',
                                style: muted,
                              ),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        spacing: 14,
                        children: [
                          RoundButton.sign(
                            sign: playing ? Sign.pause : Sign.play,
                            semanticLabel: playing
                                ? l10n.a11y_pauseAudio
                                : l10n.trim_listen,
                            onPressed: onToggle,
                            size: RoundButtonSize.player,
                          ),
                          Flexible(
                            child: Text.rich(
                              TextSpan(
                                text: formatClock(position),
                                style: time,
                                children: [
                                  TextSpan(
                                    text: ' / $totalClock',
                                    style: time.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: colors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CutWaveCard(
                      bars: bars,
                      playheadFraction: playheadFraction,
                      onSeek: onSeek,
                      total: total,
                      start: start,
                      end: end,
                      kept: kept,
                      onStartChanged: onStartChanged,
                      onEndChanged: onEndChanged,
                      marking: marking,
                      markedLength: markedLength,
                      onMarkingChanged: onMarkingChanged,
                      takenOut: takenOut,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        marking == null
                            ? l10n.trim_cutEndsHint
                            : l10n.trim_markStretchHint,
                        style: muted.copyWith(fontSize: 15),
                      ),
                    ),
                  ],
                ),
                if (marking == null && takenOut.isEmpty)
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: AppButton(
                          label: l10n.trim_takeOutStretch,
                          sign: Sign.scissors,
                          tone: HandCutButtonTone.quiet,
                          size: HandCutButtonSize.band,
                          onPressed: onTakeOut,
                        ),
                      ),
                      Expanded(
                        child: AppButton(
                          label: l10n.trim_divideIntoParts,
                          tone: HandCutButtonTone.quiet,
                          size: HandCutButtonSize.band,
                          onPressed: null,
                        ),
                      ),
                    ],
                  ),
                if (marking == null && takenOut.isNotEmpty) ...[
                  Column(
                    children: [
                      for (final stretch in takenOut)
                        _TakenOutRow(
                          from: formatClock(_at(stretch.startFraction)),
                          to: formatClock(_at(stretch.endFraction)),
                          onBringBack: onBringBack == null
                              ? null
                              : () => onBringBack!(stretch),
                        ),
                    ],
                  ),
                  AppButton(
                    label: l10n.trim_takeOutAnother,
                    sign: Sign.scissors,
                    tone: HandCutButtonTone.quiet,
                    onPressed: onTakeOut,
                  ),
                ],
                volume,
              ],
            ),
          ),
        ),
        if (marking == null)
          ScreenFoot(
            children: [AppButton(label: l10n.common_save, onPressed: onSave)],
          )
        else
          ScreenFoot(
            shares: const [5, 7],
            children: [
              AppButton(
                label: l10n.common_cancel,
                tone: HandCutButtonTone.quiet,
                onPressed: onCancelMarking,
              ),
              AppButton(
                label: l10n.trim_takeOut,
                sign: Sign.scissors,
                onPressed: onConfirmMarking,
              ),
            ],
          ),
      ],
    );
  }
}

const _fromMark = '\uE000';
const _toMark = '\uE001';

class _TakenOutRow extends StatelessWidget {
  const _TakenOutRow({
    required this.from,
    required this.to,
    required this.onBringBack,
  });

  final String from;
  final String to;
  final VoidCallback? onBringBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final style = Theme.of(
      context,
    ).textTheme.bodyLarge!.copyWith(fontSize: 15, color: colors.foreground);
    final bold = style.copyWith(fontWeight: FontWeight.w600);
    final spans = [
      for (final piece
          in l10n
              .trim_takenOut(_fromMark, _toMark)
              .split(
                RegExp('(?=[$_fromMark$_toMark])|(?<=[$_fromMark$_toMark])'),
              ))
        switch (piece) {
          _fromMark => TextSpan(text: from, style: bold),
          _toMark => TextSpan(text: to, style: bold),
          _ => TextSpan(text: piece),
        },
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          spacing: 10,
          children: [
            BrushSign(Sign.scissors, size: 15, color: colors.foreground),
            Expanded(
              child: Text.rich(TextSpan(style: style, children: spans)),
            ),
            AppLink(
              label: l10n.common_undo,
              sign: Sign.undo,
              onPressed: onBringBack,
            ),
          ],
        ),
      ),
    );
  }
}
