import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/cleaning_status_style.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_data_row.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../project/presentation/notifiers/member_notifier.dart';
import '../../../user/data/user_lookup_provider.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/split_origin_title_provider.dart';

class RecordingFileDetails extends ConsumerWidget {
  const RecordingFileDetails({super.key, required this.recording});

  final LocalRecordingEntity recording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final description = recording.description?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        if (description.isNotEmpty)
          _section(
            l10n.recording_aboutTitle,
            AppTile(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.5,
                  color: colors.foreground,
                ),
              ),
            ),
          ),
        _section(
          l10n.recording_fileDetails,
          RowGroup(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
            children: [
              for (final (label, value) in _lines(context, ref))
                AppDataRow(label: label, value: value),
            ],
          ),
        ),
      ],
    );
  }

  Widget _section(String title, Widget card) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      SectionHeader(title: title),
      card,
    ],
  );

  List<(String, String)> _lines(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final r = recording;
    final originId = r.splitFromId;
    final origin = originId == null
        ? null
        : ref.watch(splitOriginTitleProvider(originId)).valueOrNull?.trim();
    final cleaning = CleaningStatusStyle.forStatus(
      r.cleaningStatus,
      AppColors.of(context),
      l10n,
    );
    return [
      (l10n.detail_duration, formatLength(r.durationSeconds)),
      (l10n.recording_recordedOn, formatDateAndClock(r.recordedAt, locale)),
      (l10n.detail_recordedBy, _recordedBy(ref) ?? l10n.recording_unknownUser),
      (
        l10n.detail_size,
        formatSizeAndFormat(r.fileSizeBytes, r.format, locale: l10n.localeName),
      ),
      if ((r.splitIndex, r.splitSegmentCount) case (
        final int index,
        final int count,
      ))
        (l10n.recording_part, l10n.recording_partOfCount(index + 1, count)),
      if (origin != null && origin.isNotEmpty)
        (l10n.recording_splitOrigin, origin),
      if (cleaning.isFlagged) (l10n.detail_cleaning, cleaning.label),
    ];
  }

  String? _recordedBy(WidgetRef ref) {
    final userId = recording.userId;
    if (userId == null) return null;
    final member = ref
        .watch(memberNotifierProvider)
        .members
        .where((m) => m.userId == userId)
        .firstOrNull;
    if (member != null) return member.displayName ?? member.email;
    return ref.watch(userLookupProvider(userId)).asData?.value?.label;
  }
}
