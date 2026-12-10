import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../home/presentation/widgets/home_not_loaded.dart';
import 'widgets/hours_pieces.dart';
import 'widgets/project_hours.dart';
import 'widgets/subcategory_hours.dart';

class ProjectHoursScreen extends StatelessWidget {
  const ProjectHoursScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProjectHours(
      projectId: projectId,
      builder: (context, view) => UpdatingLine(
        checking: view.checking,
        child: Scaffold(
          appBar: ScreenHeader(
            title: l10n.projectHours_title,
            titleLines: headerTitleLines(context, l10n.projectHours_title),
            onBack: () => popOrGo(context, '/project/$projectId/settings'),
          ),
          body: SafeArea(
            child: view.offline ? _noInternet(view) : _sections(l10n, view),
          ),
        ),
      ),
    );
  }

  Widget _noInternet(HoursView view) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(SpacingScale.s20, 6, SpacingScale.s20, 0),
        child: HoursLead(),
      ),
      Expanded(child: HoursOffline(onRetry: view.retry)),
    ],
  );

  Widget _sections(AppLocalizations l10n, HoursView view) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SpacingScale.s16,
        6,
        SpacingScale.s16,
        SpacingScale.s48,
      ),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: SpacingScale.s4),
          child: HoursLead(),
        ),
        const SizedBox(height: 18),
        if (view.failed)
          HomeNotLoaded(
            onRetry: view.retry,
            message: l10n.projectHours_loadFailed,
          )
        else
          ArriveSwap(waiting: !view.held, shapes: const StillHourSections()),
        if (view.held)
          for (final (i, genre) in view.genres.indexed) ...[
            if (i > 0) const SizedBox(height: 18),
            SubcategoryHours(genre: genre, stat: view.stats[genre.id]),
          ],
      ],
    );
  }
}
