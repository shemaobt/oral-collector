import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

const _appName = 'Oral Collector';

final _trim = RegExp(r'^/recording/[^/]+/trim$');
final _hours = RegExp(r'^/project/[^/]+/hours$');
final _storytellers = RegExp(r'^/project/[^/]+/storytellers$');
final _newStoryteller = RegExp(
  r'^(/project/[^/]+/storytellers/new|/new-storyteller/[^/]+)$',
);
final _editStoryteller = RegExp(r'^/project/[^/]+/storytellers/[^/]+/edit$');

final _pageNameProvider = StateProvider.family<String?, String>((_, _) => null);

class PageName extends ConsumerWidget {
  const PageName({
    super.key,
    required this.location,
    required this.name,
    required this.child,
  });

  final String location;
  final String? name;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final held = ref.read(_pageNameProvider(location).notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) held.state = name;
    });
    return child;
  }
}

class ScreenTitle extends ConsumerStatefulWidget {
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
  ConsumerState<ScreenTitle> createState() => _ScreenTitleState();
}

class _ScreenTitleState extends ConsumerState<ScreenTitle> {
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
      '/login' => l10n.auth_welcomeBack,
      '/signup' => l10n.auth_createAccount,
      '/forgot-password' => l10n.auth_forgotPassword,
      '/reset-password' => l10n.auth_newPassword,
      '/import-file' => l10n.import_title,
      _ when _trim.hasMatch(location) => l10n.recording_editAudio,
      _ when _hours.hasMatch(location) => l10n.projectHours_title,
      _ when _storytellers.hasMatch(location) => l10n.storyteller_title,
      _ when _newStoryteller.hasMatch(location) => l10n.storyteller_createTitle,
      _ when _editStoryteller.hasMatch(location) => l10n.storyteller_editTitle,
      _ => ref.watch(_pageNameProvider(location)),
    };
  }
}
