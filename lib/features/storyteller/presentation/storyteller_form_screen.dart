import 'package:flutter/material.dart';

import '../../../core/router/navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/pinned_foot.dart';
import '../../../shared/widgets/screen_header.dart';
import 'storyteller_form.dart';
import 'storyteller_form_location.dart';

class StorytellerFormScreen extends StatelessWidget {
  const StorytellerFormScreen({
    super.key,
    required this.projectId,
    this.storytellerId,
    this.fromProjectPage = false,
  });

  final String projectId;
  final String? storytellerId;
  final bool fromProjectPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PinnedFoot(
      child: Scaffold(
        appBar: ScreenHeader(
          title: storytellerId == null
              ? l10n.storyteller_createTitle
              : l10n.storyteller_editTitle,
          onClose: () => popOrGo(
            context,
            storytellerFormOpener(projectId, fromProjectPage: fromProjectPage),
          ),
        ),
        body: StorytellerForm(
          projectId: projectId,
          storytellerId: storytellerId,
          fromProjectPage: fromProjectPage,
        ),
      ),
    );
  }
}
