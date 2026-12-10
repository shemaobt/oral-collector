import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../domain/entities/local_recording_entity.dart';

class RecordingAbout extends StatelessWidget {
  const RecordingAbout({super.key, required this.recording});

  final LocalRecordingEntity recording;

  static bool showsFor(LocalRecordingEntity recording) =>
      recording.description?.trim().isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        SectionHeader(title: AppLocalizations.of(context).recording_aboutTitle),
        AppTile(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Text(
            recording.description!.trim(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 1.5,
              color: AppColors.of(context).foreground,
            ),
          ),
        ),
      ],
    );
  }
}
