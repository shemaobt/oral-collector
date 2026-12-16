import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../app_version_providers.dart';
import '../domain/store_builds.dart';
import 'forced_update.dart';
import 'update_notice.dart';

const _home = '/home';

class UpdateNoticeHost extends ConsumerStatefulWidget {
  const UpdateNoticeHost({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<UpdateNoticeHost> createState() => _UpdateNoticeHostState();
}

class _UpdateNoticeHostState extends ConsumerState<UpdateNoticeHost> {
  bool _told = false;
  bool _blocked = false;

  GoRouterDelegate get _delegate => widget.router.routerDelegate;

  @override
  void initState() {
    super.initState();
    _delegate.addListener(_tellWhenDue);
  }

  @override
  void dispose() {
    _delegate.removeListener(_tellWhenDue);
    super.dispose();
  }

  void _tellWhenDue() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _tellIfDue());

  bool get _isOnInicio {
    final matches = _delegate.currentConfiguration;
    return matches.isNotEmpty &&
        matches.last.matchedLocation == _home &&
        _delegate.navigatorKey.currentState?.canPop() == false;
  }

  bool get _isRecording {
    final session = ref.read(recordingSessionNotifierProvider);
    return session.isInProgress || session.isFinalizing;
  }

  void _tellIfDue() {
    if (_told || !mounted) return;
    final builds = ref.read(storeBuildsProvider).valueOrNull;
    final context = _delegate.navigatorKey.currentContext;
    if (context == null || builds == null || !_isOnInicio || _isRecording) {
      return;
    }
    final build = ref.read(appBuildProvider);
    if (isBelowMinimum(build, builds)) {
      setState(() => _told = _blocked = true);
    } else if (isBehindNewest(build, builds)) {
      _told = true;
      showUpdateNotice(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(storeBuildsProvider, (_, _) => _tellWhenDue());
    ref.listen(
      recordingSessionNotifierProvider.select(
        (s) => s.isInProgress || s.isFinalizing,
      ),
      (_, _) => _tellWhenDue(),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(excluding: _blocked, child: widget.child),
        if (_blocked) const ForcedUpdateScreen(),
      ],
    );
  }
}
