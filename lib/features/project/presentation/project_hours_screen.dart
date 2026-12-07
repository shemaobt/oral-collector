import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../genre/domain/entities/genre.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../../genre/presentation/notifiers/genre_state.dart';
import '../../home/presentation/widgets/home_not_loaded.dart';
import '../../recording/domain/entities/classification.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../domain/entities/stats.dart';
import 'notifiers/stats_notifier.dart';
import 'widgets/hours_pieces.dart';
import 'widgets/subcategory_hours.dart';

class ProjectHoursScreen extends ConsumerStatefulWidget {
  const ProjectHoursScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectHoursScreen> createState() => _ProjectHoursScreenState();
}

class _ProjectHoursScreenState extends ConsumerState<ProjectHoursScreen> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_askWhenOnline);
  }

  List<Genre> _shown(GenreState state) => [
    for (final g in state.genres)
      if (g.id != kUnclassifiedGenreId) g,
  ];

  bool _isHeld(GenreState genres, String? answeredFor) =>
      _shown(genres).isNotEmpty && answeredFor == widget.projectId;

  void _askWhenOnline() {
    if (mounted && ref.read(syncNotifierProvider).isOnline) _ask();
  }

  void _ask() {
    setState(() => _failed = false);
    unawaited(_load());
  }

  Future<void> _load() async {
    await Future.wait([
      ref
          .read(statsNotifierProvider.notifier)
          .fetchGenreStats(widget.projectId),
      ref
          .read(genreNotifierProvider.notifier)
          .fetchGenres()
          .catchError((_) {}, test: (e) => e is Exception),
    ]);
    if (!mounted) return;
    final answeredFor = ref.read(statsNotifierProvider).answeredFor;
    if (!_isHeld(ref.read(genreNotifierProvider), answeredFor)) {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final genreState = ref.watch(genreNotifierProvider);
    final stats = ref.watch(statsNotifierProvider);
    final held = _isHeld(genreState, stats.answeredFor);
    final noInternet =
        !held &&
        ref.watch(
          syncNotifierProvider.select(
            (s) => s.connectivityKnown && !s.isOnline,
          ),
        );

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _askWhenOnline();
    });

    return UpdatingLine(
      checking: held && (stats.isLoading || genreState.isLoading),
      child: Scaffold(
        appBar: ScreenHeader(
          title: l10n.projectHours_title,
          onBack: () =>
              popOrGo(context, '/project/${widget.projectId}/settings'),
        ),
        body: SafeArea(
          child: noInternet
              ? _noInternet()
              : _sections(l10n, _shown(genreState), stats.genreStats, held),
        ),
      ),
    );
  }

  Widget _noInternet() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(SpacingScale.s20, 6, SpacingScale.s20, 0),
        child: HoursLead(),
      ),
      Expanded(child: HoursOffline(onRetry: _ask)),
    ],
  );

  Widget _sections(
    AppLocalizations l10n,
    List<Genre> genres,
    Map<String, GenreStat> stats,
    bool held,
  ) {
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
        if (_failed && !held)
          HomeNotLoaded(onRetry: _ask, message: l10n.projectHours_loadFailed)
        else
          ArriveSwap(waiting: !held, shapes: const StillHourSections()),
        if (held)
          for (final (i, genre) in genres.indexed) ...[
            if (i > 0) const SizedBox(height: 18),
            SubcategoryHours(genre: genre, stat: stats[genre.id]),
          ],
      ],
    );
  }
}
