import '../../../../l10n/app_localizations.dart';
import '../../../shared/utils/recording_description.dart';
import 'file_import_entry.dart';

bool isImportEntryValid(FileImportEntry entry) =>
    isDescriptionSufficient(entry.descriptionController.text);

/// Inline message for [entry]'s description field, or null when it says enough.
///
/// Only surfaces once [hasError] is set — the screen flags entries when the
/// user presses save, the same moment the classification fields turn red.
String? descriptionErrorText(
  AppLocalizations l10n,
  FileImportEntry entry,
  bool hasError,
) => hasError && !isDescriptionSufficient(entry.descriptionController.text)
    ? l10n.recording_descriptionTooShort(minDescriptionGraphemes)
    : null;
