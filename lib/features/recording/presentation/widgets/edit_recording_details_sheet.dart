// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../notifiers/recording_detail_notifier.dart';

class EditRecordingDetailsResult {
  const EditRecordingDetailsResult({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;
}

typedef SaveDetails =
    Future<RecordingMutationResult> Function(
      EditRecordingDetailsResult details,
    );

/// The sheet closes only once [onSave] says the details were saved, so a
/// refusal keeps what was typed.
Future<void> showEditRecordingDetailsSheet(
  BuildContext context, {
  required String initialTitle,
  required String initialDescription,
  required SaveDetails onSave,
  bool forDescription = false,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _EditRecordingDetailsSheet(
      initialTitle: initialTitle,
      initialDescription: initialDescription,
      onSave: onSave,
      forDescription: forDescription,
    ),
  );
}

class _EditRecordingDetailsSheet extends StatefulWidget {
  const _EditRecordingDetailsSheet({
    required this.initialTitle,
    required this.initialDescription,
    required this.onSave,
    required this.forDescription,
  });

  final String initialTitle;
  final String initialDescription;
  final SaveDetails onSave;
  final bool forDescription;

  @override
  State<_EditRecordingDetailsSheet> createState() =>
      _EditRecordingDetailsSheetState();
}

class _EditRecordingDetailsSheetState
    extends State<_EditRecordingDetailsSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _titleError;
  late bool _tooShort =
      widget.forDescription &&
      !isDescriptionSufficient(widget.initialDescription.trim());
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    final l10n = AppLocalizations.of(context);
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = l10n.recording_titleRequired);
      return;
    }
    final description = _descriptionController.text.trim();
    if (!isDescriptionSufficient(description)) {
      setState(() => _tooShort = true);
      return;
    }
    final notice = quickNoticeOf(context);
    final route = ModalRoute.of(context)!;
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final outcome = await widget.onSave(
      EditRecordingDetailsResult(title: title, description: description),
    );
    if (mounted) setState(() => _saving = false);
    void close() {
      if (route.isCurrent) navigator.pop();
    }

    switch (outcome) {
      case RecordingMutationResult.success:
        close();
        notice.show(l10n.recording_detailsSaved);
      case RecordingMutationResult.savedLocallyOnly:
        close();
        notice.show(l10n.recording_savedOnDeviceOnly, sign: Sign.device);
      case RecordingMutationResult.titleConflict:
        if (mounted) setState(() => _titleError = l10n.recording_nameTaken);
      case RecordingMutationResult.forbidden:
        notice.show(
          l10n.recording_updateNoPermission,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.failed:
        notice.show(l10n.recording_updateFailed, tone: QuickNoticeTone.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SpacingScale.s20,
          SpacingScale.s24,
          SpacingScale.s20,
          SpacingScale.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.recording_editDetails,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.common_cancel),
                ),
              ],
            ),
            const SizedBox(height: SpacingScale.s12),
            Text(
              l10n.recording_title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: SpacingScale.s8),
            TextField(
              controller: _titleController,
              autofocus: true,
              maxLines: 1,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: l10n.recording_titleHint,
                errorText: _titleError,
                errorMaxLines: 3,
                filled: true,
                fillColor: colors.surfaceAlt,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r12),
                  borderSide: BorderSide(color: colors.accent, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: SpacingScale.s16,
                  vertical: SpacingScale.s12,
                ),
              ),
              onChanged: (_) {
                if (_titleError != null) {
                  setState(() => _titleError = null);
                }
              },
            ),
            const SizedBox(height: SpacingScale.s16),
            Text(
              l10n.recording_description,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: SpacingScale.s8),
            TextField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 6,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: l10n.recording_descriptionHint,
                errorText: !_tooShort
                    ? null
                    : widget.forDescription
                    ? l10n.recording_descriptionTooShortToSend
                    : l10n.recording_descriptionTooShort(
                        minDescriptionGraphemes,
                      ),
                errorMaxLines: 3,
                filled: true,
                fillColor: colors.surfaceAlt,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r12),
                  borderSide: BorderSide(color: colors.accent, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: SpacingScale.s16,
                  vertical: SpacingScale.s12,
                ),
              ),
              onChanged: (_) {
                if (_tooShort) setState(() => _tooShort = false);
              },
            ),
            const SizedBox(height: SpacingScale.s20),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _saving ? null : _onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(RadiusScale.r16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l10n.recording_saveChanges,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
