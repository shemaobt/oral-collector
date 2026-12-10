import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../domain/entities/storyteller.dart';
import '../storyteller_form.dart';
import 'storyteller_picker_sheet.dart';

Future<Storyteller?> showStorytellerPickerSheet(
  BuildContext context, {
  required String projectId,
  bool showAddNew = false,
  String? chosenId,
}) => chooseStorytellerOrAdd(
  context,
  projectId: projectId,
  choose: () => showAppSheet<Object?>(
    context: context,
    isScrollControlled: true,
    scrollable: false,
    useSafeArea: true,
    builder: (_) => StorytellerPickerSheet(
      projectId: projectId,
      showAddNew: showAddNew,
      chosenId: chosenId,
    ),
  ),
);

Future<Storyteller?> chooseStorytellerOrAdd(
  BuildContext context, {
  required String projectId,
  required Future<Object?> Function() choose,
}) async {
  while (true) {
    final result = await choose();
    if (result is! NewStorytellerRequest || !context.mounted) {
      return result as Storyteller?;
    }
    final created = AppWindow.contains(context)
        ? await showStorytellerWindow(context, projectId: projectId)
        : await context.push<Storyteller>(
            '/project/$projectId/storytellers/new',
          );
    if (created != null || !context.mounted) return created;
  }
}
