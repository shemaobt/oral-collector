import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/navigation.dart';

class BackToOrigin extends ConsumerWidget {
  const BackToOrigin({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origin = ref.watch(recordingsBackToProvider);
    return PopScope(
      canPop: origin == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || origin == null) return;
        ref.read(recordingsBackToProvider.notifier).state = null;
        context.go('/home');
        for (final page in origin) {
          unawaited(context.push<void>(page));
        }
      },
      child: child,
    );
  }
}
