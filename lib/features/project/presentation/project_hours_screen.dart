import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../genre/domain/entities/genre.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../../recording/domain/entities/classification.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../domain/entities/stats.dart';
import 'notifiers/stats_notifier.dart';
import 'widgets/subcategory_hours.dart';

class ProjectHoursScreen extends ConsumerStatefulWidget {
  const ProjectHoursScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectHoursScreen> createState() => _ProjectHoursScreenState();
}

class _ProjectHoursScreenState extends ConsumerState<ProjectHoursScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_askWhenOnline);
  }

  void _askWhenOnline() {
    if (mounted && ref.read(syncNotifierProvider).isOnline) _ask();
  }

  void _ask() {
    unawaited(
      ref
          .read(statsNotifierProvider.notifier)
          .fetchGenreStats(widget.projectId),
    );
    unawaited(
      ref
          .read(genreNotifierProvider.notifier)
          .fetchGenres()
          .catchError((_) {}, test: (e) => e is Exception),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final genreState = ref.watch(genreNotifierProvider);
    final stats = ref.watch(statsNotifierProvider);
    final genres = [
      for (final g in genreState.genres)
        if (g.id != kUnclassifiedGenreId) g,
    ];
    final held = genres.isNotEmpty && stats.answeredFor == widget.projectId;

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _askWhenOnline();
    });

    return Scaffold(
      appBar: ScreenHeader(
        title: l10n.projectHours_title,
        onBack: () => popOrGo(context, '/project/${widget.projectId}/settings'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpacingScale.s20,
                6,
                SpacingScale.s20,
                0,
              ),
              child: Text(
                l10n.projectHours_lead,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.45,
                  color: AppColors.of(context).secondary,
                ),
              ),
            ),
            Expanded(child: _sections(genres, stats.genreStats, held)),
          ],
        ),
      ),
    );
  }

  Widget _sections(
    List<Genre> genres,
    Map<String, GenreStat> stats,
    bool held,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SpacingScale.s16,
        18,
        SpacingScale.s16,
        SpacingScale.s48,
      ),
      children: [
        if (held)
          for (final (i, genre) in genres.indexed) ...[
            if (i > 0) const SizedBox(height: 18),
            SubcategoryHours(genre: genre, stat: stats[genre.id]),
          ],
      ],
    );
  }
}
