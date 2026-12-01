import '../../../../l10n/app_localizations.dart';

String pendingOnDeviceMessage(
  AppLocalizations l10n, {
  required int unsent,
  required int unsaved,
}) {
  if (unsaved == 0) return l10n.profile_leavePendingUnsent(unsent);
  if (unsent == 0) return l10n.profile_leavePendingUnsaved(unsaved);
  return l10n.profile_leavePendingBoth(unsent, unsaved);
}
