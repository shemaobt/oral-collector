import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/providers/role_provider.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../domain/entities/storyteller.dart';
import '../notifiers/project_storytellers_notifier.dart';

typedef StorytellersView = ({
  List<Storyteller> held,
  bool waiting,
  bool checking,
  bool arriving,
  Future<void> Function() refetch,
});

class ProjectStorytellers extends ConsumerStatefulWidget {
  const ProjectStorytellers({
    super.key,
    required this.projectId,
    required this.builder,
  });

  final String projectId;
  final Widget Function(BuildContext context, StorytellersView view) builder;

  @override
  ConsumerState<ProjectStorytellers> createState() =>
      _ProjectStorytellersState();
}

class _ProjectStorytellersState extends ConsumerState<ProjectStorytellers> {
  bool _arriving = false;
  bool _asking = true;
  bool _shown = true;

  Future<void> _fetch() => ref
      .read(projectStorytellersNotifierProvider.notifier)
      .fetch(widget.projectId);

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      unawaited(
        ref
            .read(roleNotifierProvider.notifier)
            .fetchRoleForProject(widget.projectId),
      );
      await _fetch();
      if (mounted) setState(() => _asking = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (shown && !_shown) Future.microtask(_takeBackProject);
    _shown = shown;
  }

  void _takeBackProject() {
    if (!mounted) return;
    final held = ref.read(projectStorytellersNotifierProvider).projectId;
    if (held == widget.projectId) return;
    unawaited(_fetch());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectStorytellersNotifierProvider);
    final own = state.projectId == widget.projectId;
    final held = own ? state.storytellers : const <Storyteller>[];

    ref.listen<String?>(
      projectStorytellersNotifierProvider.select((s) => s.projectId),
      (_, next) {
        if (TickerMode.valuesOf(context).enabled) _takeBackProject();
      },
    );

    ref.listen<bool>(
      projectStorytellersNotifierProvider.select((s) => s.isLoading),
      (wasLoading, loading) {
        if (wasLoading != true || loading) return;
        _arriving = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _arriving = false);
      },
    );

    ref.listen<bool>(syncNotifierProvider.select((s) => s.isOnline), (
      prev,
      next,
    ) {
      if (next && prev == false) unawaited(_fetch());
    });

    return widget.builder(context, (
      held: held,
      waiting: held.isEmpty && (state.isLoading || !own || _asking),
      checking: state.isLoading && held.isNotEmpty,
      arriving: _arriving,
      refetch: _fetch,
    ));
  }
}
