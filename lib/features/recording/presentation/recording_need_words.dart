import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../domain/recording_row_state.dart';
import '../domain/upload_stop_cause.dart';

String needSentence(AppLocalizations l10n, RecordingNeed need) =>
    switch (need) {
      RecordingNeed.nameTaken => l10n.recording_needNameTaken,
      RecordingNeed.descriptionTooShort => l10n.recording_needDescriptionShort,
      RecordingNeed.sendStopped => l10n.recording_needSendStopped,
      RecordingNeed.audioRefused => l10n.recording_needAudioRefused,
      RecordingNeed.editedAudioRefused => l10n.recording_needEditedAudioRefused,
      RecordingNeed.audioGone => l10n.recording_needAudioGone,
      RecordingNeed.secondaryEqualsPrimary => l10n.recording_needSecondaryEqual,
      RecordingNeed.detailsNotSent ||
      RecordingNeed.detailsForbidden => l10n.recording_needDetailsNotSent,
    };

String? needCause(
  AppLocalizations l10n,
  RecordingNeed need,
  UploadStopCause? cause,
) => need != RecordingNeed.sendStopped
    ? null
    : switch (cause) {
        UploadStopCause.noNetwork => l10n.recording_uploadStoppedNoNetwork,
        UploadStopCause.projectRefused =>
          l10n.recording_uploadStoppedProjectRefused,
        UploadStopCause.other || null => null,
      };

(String, Sign?) needButton(AppLocalizations l10n, RecordingNeedAction action) =>
    switch (action) {
      RecordingNeedAction.rename => (l10n.recording_needRename, Sign.pencil),
      RecordingNeedAction.writeDescription => (
        l10n.recording_needWriteDescription,
        Sign.pencil,
      ),
      RecordingNeedAction.retry => (l10n.common_retry, Sign.again),
      RecordingNeedAction.delete => (l10n.common_delete, null),
      RecordingNeedAction.removeSecondary => (
        l10n.recording_needRemoveSecondary,
        null,
      ),
      RecordingNeedAction.editAgain => (
        l10n.recording_needEditAgain,
        Sign.pencil,
      ),
    };
