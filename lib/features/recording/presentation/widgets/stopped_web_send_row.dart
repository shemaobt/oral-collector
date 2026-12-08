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
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/upload_status_badge.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/storyteller_names_provider.dart';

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
    if (!hasStoredAudio && onContinue != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SpacingScale.s12,
        children: [
          Text(
            l10n.recording_stoppedPickFile(name, length),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: AppColors.of(context).foreground,
            ),
          ),
          Row(
            spacing: SpacingScale.s8,
            children: [
              discard,
              Expanded(
                child: AppButton(
                  label: l10n.recording_pickFileAgain,
                  sign: Sign.file,
                  size: HandCutButtonSize.small,
                  onPressed: onContinue,
                ),
              ),
            ],
          ),
        ],
      );
    }
    final genre = ref.watch(
      genreNotifierProvider.select(
        (s) => s.genres.where((g) => g.id == send.genreId).firstOrNull,
      ),
    );
    final size = send.fileSizeBytes;
    return AppRow(
      kind: AppRowKind.needsYou,
      lead: AppDisc(
        tone: DiscTone.onCard,
        child: BrushSign(genre == null ? Sign.tag : genreSign(genre.icon)),
      ),
      title: name,
      detailLead:
          send.storytellerName ??
          ref.watch(storytellerNamesProvider).valueOrNull?[send.storytellerId],
      detail: [
        length,
        l10n.recording_sendStoppedAt(
          size > 0 ? send.uploadedBytes * 100 ~/ size : 0,
        ),
      ].join(' · '),
      state: onContinue == null
          ? UploadStatusBadge(
              status: 'uploading',
              percent: sendingPercent,
              compact: true,
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: SpacingScale.s8,
              children: [
                discard,
                AppButton(
                  label: l10n.common_continue,
                  sign: Sign.up,
                  size: HandCutButtonSize.small,
                  onPressed: onContinue,
                ),
              ],
            ),
    );
  }
}
