import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_table.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/storyteller_names_provider.dart';
import 'recording_row.dart';

class RecordingsTable extends ConsumerWidget {
  const RecordingsTable({
    super.key,
    required this.recordings,
    required this.onOpen,
  });

  final List<LocalRecordingEntity> recordings;
  final ValueChanged<LocalRecordingEntity> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final body = text.bodyLarge?.copyWith(fontSize: 15);
    final signs = {
      for (final g in ref.watch(genreNotifierProvider).genres)
        g.id: genreSign(g.icon),
    };
    final names = ref.watch(storytellerNamesProvider).valueOrNull;
    Text cell(String value, [TextStyle? style]) =>
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return AppTable(
      columns: [
        const AppTableColumn.fixed('', 44),
        AppTableColumn.share(l10n.home_tableRecording, 22),
        AppTableColumn.share(l10n.detail_storyteller, 12),
        AppTableColumn.fixed(l10n.detail_duration, 80),
        AppTableColumn.fixed(l10n.home_tableWhen, 110),
        AppTableColumn.fixed(l10n.home_tableState, 120, end: true),
      ],
      rows: [
        for (final r in recordings)
          AppTableRow(
            onTap: () => onOpen(r),
            cells: [
              AppDisc(
                tone: DiscTone.onCard,
                child: BrushSign(signs[r.genreId] ?? Sign.tag),
              ),
              cell(
                switch (r.title?.trim() ?? '') {
                  '' => formatDayAndTime(r.recordedAt, locale),
                  final title => title,
                },
                text.bodyLarge?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              cell(
                r.storytellerName ??
                    names?[r.storytellerId] ??
                    l10n.recordings_noStoryteller,
                body,
              ),
              cell(
                formatLength(r.durationSeconds),
                body?.copyWith(
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              cell(
                formatWhen(
                  r.recordedAt,
                  now: DateTime.now(),
                  locale: locale,
                  l10n: l10n,
                ),
                body?.copyWith(color: colors.secondary),
              ),
              RecordingStateMark(r),
            ],
          ),
      ],
    );
  }
}
