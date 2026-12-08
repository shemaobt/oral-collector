import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../genre/domain/entities/genre.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../genre/presentation/notifiers/genre_state.dart';
import '../../../recording/domain/entities/classification.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../domain/entities/stats.dart';
import '../notifiers/stats_notifier.dart';

typedef HoursView = ({
  List<Genre> genres,
  Map<String, GenreStat> stats,
  bool held,
  bool failed,
  bool offline,
  bool checking,
  VoidCallback retry,
});

class ProjectHours extends ConsumerStatefulWidget {
  const ProjectHours({
    super.key,
    required this.projectId,
    required this.builder,
  });

  final String projectId;
  final Widget Function(BuildContext context, HoursView view) builder;

  @override
  ConsumerState<ProjectHours> createState() => _ProjectHoursState();
}

class _ProjectHoursState extends ConsumerState<ProjectHours> {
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
    final genreState = ref.watch(genreNotifierProvider);
    final stats = ref.watch(statsNotifierProvider);
    final held = _isHeld(genreState, stats.answeredFor);
    final offline =
        !held &&
        ref.watch(
          syncNotifierProvider.select(
            (s) => s.connectivityKnown && !s.isOnline,
          ),
        );

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _askWhenOnline();
    });

    return widget.builder(context, (
      genres: _shown(genreState),
      stats: stats.genreStats,
      held: held,
      failed: _failed && !held,
      offline: offline,
      checking: held && (stats.isLoading || genreState.isLoading),
      retry: _ask,
    ));
  }
}
