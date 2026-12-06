import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/needs_you_block.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/recording_row_state.dart';
import '../recording_need_words.dart';
import 'recording_needs_block.dart';
import 'recording_row.dart';

class RecordingsNeedsYouBlock extends StatelessWidget {
  const RecordingsNeedsYouBlock({
    super.key,
    required this.recordings,
    required this.canEdit,
    required this.onOpen,
    required this.onAction,
  });

  final List<LocalRecordingEntity> recordings;
  final bool Function(LocalRecordingEntity) canEdit;
  final ValueChanged<LocalRecordingEntity> onOpen;
  final void Function(LocalRecordingEntity, RecordingNeedAction) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NeedsYouBlock(
      title: l10n.sendState_needsYou,
      children: [
        for (final recording in recordings)
          _Entry(
            recording: recording,
            need: recordingNeeds(recording).firstOrNull,
            canEdit: canEdit(recording),
            onOpen: () => onOpen(recording),
            onAction: (action) => onAction(recording, action),
          ),
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.recording,
    required this.need,
    required this.canEdit,
    required this.onOpen,
    required this.onAction,
  });

  final LocalRecordingEntity recording;
  final RecordingNeed? need;
  final bool canEdit;
  final VoidCallback onOpen;
  final ValueChanged<RecordingNeedAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final need = this.need;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        RecordingRow(
          recording: recording,
          onTap: onOpen,
          reason: need == null
              ? l10n.sendState_needsYou
              : needSentence(l10n, need),
        ),
        if (need != null)
          needActionButton(l10n, need, canEdit: canEdit, onAction: onAction),
      ],
    );
  }
}
