import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

const _appName = 'Oral Collector';

class ScreenTitle extends StatefulWidget {
  const ScreenTitle({
    super.key,
    required this.router,
    required this.isWeb,
    required this.child,
  });

  final GoRouter router;
  final bool isWeb;
  final Widget child;

  @override
  State<ScreenTitle> createState() => _ScreenTitleState();
}

class _ScreenTitleState extends State<ScreenTitle> {
  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_follow);
    _follow();
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) setState(() {});
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isWeb) return widget.child;
    final matches = widget.router.routerDelegate.currentConfiguration;
    final name = matches.isEmpty
        ? null
        : _nameOf(context, matches.last.matchedLocation);
    return Title(
      title: name == null ? _appName : '$name · $_appName',
      color: Theme.of(context).colorScheme.primary,
      child: widget.child,
    );
  }

  String? _nameOf(BuildContext context, String location) {
    final l10n = AppLocalizations.of(context);
    return switch (location) {
      '/home' => l10n.nav_home,
      '/recordings' => l10n.nav_recordings,
      '/record' => l10n.nav_record,
      '/profile' => l10n.nav_profile,
      '/admin' => l10n.profile_administration,
      _ => null,
    };
  }
}
