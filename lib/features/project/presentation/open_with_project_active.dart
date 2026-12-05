import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/observability/error_reporter.dart';
import '../../../core/router/navigation.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../recording/presentation/widgets/finish_recording_first.dart';
import '../domain/entities/project.dart';
import 'notifiers/project_notifier.dart';

Future<void> openWithProjectActive(
  BuildContext context,
  WidgetRef ref,
  Project project,
  String location, {
  required List<String> backTo,
  VoidCallback? beforeOpen,
}) async {
  final active = ref.read(projectNotifierProvider).activeProject;
  if (active?.id != project.id) {
    if (refusedWhileRecording(context, ref)) return;
    try {
      await ref
          .read(projectNotifierProvider.notifier)
          .setActiveProject(project);
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      if (context.mounted) showErrorNotice(context, e);
      return;
    }
  }
  if (!context.mounted) return;
  beforeOpen?.call();
  if (!ref.read(isWebPlatformProvider)) {
    ref.read(recordingsBackToProvider.notifier).state = backTo;
  }
  context.go(location);
}
