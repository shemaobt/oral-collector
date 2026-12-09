import 'package:flutter/widgets.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../home/presentation/widgets/home_not_loaded.dart';
import 'hours_pieces.dart';
import 'project_hours.dart';
import 'subcategory_hours.dart';

class HoursSection extends StatelessWidget {
  const HoursSection({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProjectHours(
      projectId: projectId,
      builder: (context, view) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: l10n.projectHours_title),
          const SizedBox(height: SpacingScale.s4),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: SpacingScale.s4),
            child: HoursLead(),
          ),
          const SizedBox(height: 10),
          if (view.offline)
            HoursOffline(onRetry: view.retry)
          else if (view.failed)
            HomeNotLoaded(
              onRetry: view.retry,
              message: l10n.projectHours_loadFailed,
            )
          else if (!view.held)
            const StillHourSections()
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SpacingScale.s12,
              children: [
                for (final genre in view.genres)
                  GenreHoursCard(
                    key: ValueKey(genre.id),
                    genre: genre,
                    stat: view.stats[genre.id],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
