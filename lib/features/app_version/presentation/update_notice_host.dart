import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app_version_providers.dart';
import '../domain/store_builds.dart';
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

  bool get _isOnInicio =>
      _delegate.currentConfiguration.last.matchedLocation == _home &&
      _delegate.navigatorKey.currentState?.canPop() == false;

  void _tellIfDue() {
    final builds = ref.read(storeBuildsProvider).valueOrNull;
    final context = _delegate.navigatorKey.currentContext;
    if (_told ||
        !mounted ||
        context == null ||
        builds == null ||
        !isBehindNewest(ref.read(appBuildProvider), builds) ||
        !_isOnInicio) {
      return;
    }
    _told = true;
    showUpdateNotice(context);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(storeBuildsProvider, (_, _) => _tellWhenDue());
    return widget.child;
  }
}
