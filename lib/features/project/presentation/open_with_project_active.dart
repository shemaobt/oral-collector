import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/observability/error_reporter.dart';
import '../../../core/router/navigation.dart';
import '../../../shared/widgets/error_notice.dart';
import '../domain/entities/project.dart';
import 'notifiers/project_notifier.dart';

Future<void> openWithProjectActive(
  BuildContext context,
  WidgetRef ref,
  Project project,
  String location,
) async {
  final active = ref.read(projectNotifierProvider).activeProject;
  if (active?.id != project.id) {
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
  await openScreen<void>(context, ref, location);
}
