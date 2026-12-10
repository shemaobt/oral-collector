import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/name_and_state.dart';
import '../../../../shared/widgets/upload_status_badge.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/storyteller_names_provider.dart';

const _besideWidth = 640.0;

class StoppedWebSendRow extends ConsumerWidget {
  const StoppedWebSendRow({
    super.key,
    required this.send,
    required this.hasStoredAudio,
    required this.sendingPercent,
    required this.onContinue,
    required this.onDiscard,
  });

  final LocalRecordingEntity send;
  final bool hasStoredAudio;
  final int? sendingPercent;
  final VoidCallback? onContinue;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = send.title?.trim() ?? '';
    final name = title.isEmpty
        ? formatDayAndTime(send.recordedAt, l10n.localeName)
        : title;
    final length = formatLength(send.durationSeconds);
    final discard = AppWordButton(
      label: l10n.common_discard,
      small: true,
      onPressed: onDiscard,
    );
    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    if (!hasStoredAudio && onContinue != null) {
      final pick = AppButton(
        label: l10n.recording_pickFileAgain,
        sign: Sign.file,
        size: HandCutButtonSize.small,
        onPressed: onContinue,
      );
      final sentence = Text(
        l10n.recording_stoppedPickFile(name, length),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 13,
          color: AppColors.of(context).foreground,
        ),
      );
      return LayoutBuilder(
        builder: (context, box) {
          final fits =
              wide &&
              box.maxWidth >=
                  MediaQuery.textScalerOf(context).scale(_besideWidth);
          if (fits) {
            return NameAndState(
              name: DefaultTextStyle(
                style: DefaultTextStyle.of(context).style,
                child: sentence,
              ),
              state: _Actions([discard, pick]),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SpacingScale.s12,
            children: [
              sentence,
              _Actions([discard, pick]),
            ],
          );
        },
      );
    }
    final genre = ref.watch(
      genreNotifierProvider.select(
        (s) => s.genres.where((g) => g.id == send.genreId).firstOrNull,
      ),
    );
    final size = send.fileSizeBytes;
    final actions = _Actions([
      discard,
      AppButton(
        label: l10n.common_continue,
        sign: Sign.up,
        size: HandCutButtonSize.small,
        onPressed: onContinue,
      ),
    ]);
    final row = AppRow(
      kind: AppRowKind.needsYou,
      lead: AppDisc(
        tone: DiscTone.onCard,
        child: BrushSign(genre == null ? Sign.tag : genreSign(genre.icon)),
      ),
      title: name,
      detailLead:
          send.storytellerName ??
          ref.watch(storytellerNamesProvider).valueOrNull?[send.storytellerId],
      detail: onContinue == null
          ? length
          : [
              length,
              l10n.recording_sendStoppedAt(
                size > 0 ? send.uploadedBytes * 100 ~/ size : 0,
              ),
            ].join(' · '),
      state: onContinue == null
          ? UploadStatusBadge(
              status: 'uploading',
              percent: sendingPercent ?? 0,
              compact: true,
            )
          : wide
          ? actions
          : null,
    );
    if (onContinue == null || wide) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SpacingScale.s8,
      children: [row, actions],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => OverflowBar(
    alignment: MainAxisAlignment.end,
    overflowAlignment: OverflowBarAlignment.end,
    spacing: SpacingScale.s8,
    overflowSpacing: SpacingScale.s8,
    children: children,
  );
}
