// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/config/upload_retry_policy.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/cleaning_status_style.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/upload_refusal.dart';
import 'metadata_sync_mark.dart';

class RecordingStatusSection extends StatelessWidget {
  const RecordingStatusSection({
    super.key,
    required this.recording,
    required this.colors,
    required this.theme,
    required this.onToggleCleaning,
    this.onRetryUpload,
  });

  final LocalRecordingEntity recording;
  final AppColorSet colors;
  final ThemeData theme;
  final VoidCallback onToggleCleaning;
  final VoidCallback? onRetryUpload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final cleaningStyle = CleaningStatusStyle.forStatus(
      recording.cleaningStatus,
      colors,
      l10n,
    );
    final metadataSync = MetadataSyncStyle.forStatus(
      recording.metadataSyncStatus,
      colors,
      l10n,
    );
    return Container(
      padding: const EdgeInsets.all(SpacingScale.s16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(RadiusScale.r16),
        border: Border.all(color: colors.border.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.detail_status,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: SpacingScale.s16),
          StatusRow(
            icon: _uploadIcon(),
            iconColor: _uploadColor(),
            label: l10n.detail_upload,
            value: _uploadLabel(l10n),
            valueColor: _uploadColor(),
            trailing: onRetryUpload != null
                ? TextButton(
                    onPressed: onRetryUpload,
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: SpacingScale.s8,
                        vertical: SpacingScale.s4,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n.detail_retry,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : null,
            colors: colors,
            theme: theme,
          ),
          _divider(),
          // Directly under the upload row, and only when there is something to
          // say. The two axes are independent — an edit can be stuck on a
          // recording whose audio the server verified long ago — so the row
          // has to be adjacent enough to be read against the upload's answer,
          // and worded so it is never read as part of it.
          if (metadataSync != null) ...[
            StatusRow(
              icon: metadataSync.icon,
              iconColor: metadataSync.color,
              label: l10n.detail_metadataSync,
              value: metadataSync.label,
              valueColor: metadataSync.color,
              colors: colors,
              theme: theme,
            ),
            _divider(),
          ],
          StatusRow(
            icon: cleaningStyle.icon,
            iconColor: cleaningStyle.color,
            label: l10n.detail_cleaning,
            value: cleaningStyle.label,
            valueColor: cleaningStyle.color,
            colors: colors,
            theme: theme,
          ),
          _divider(),
          StatusRow(
            icon: LucideIcons.calendar,
            iconColor: colors.secondary,
            label: l10n.detail_recorded,
            value: _formatShortDate(recording.recordedAt, locale),
            valueColor: colors.foreground,
            colors: colors,
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _divider() => Padding(
    padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
    child: Divider(height: 1, color: colors.border.withValues(alpha: 0.15)),
  );

  String _formatShortDate(DateTime date, String locale) {
    return intl.DateFormat.yMMMd(locale).format(date);
  }

  IconData _uploadIcon() {
    switch (recording.uploadStatus) {
      case 'uploaded':
      case 'verified':
        return LucideIcons.checkCircle2;
      case 'uploading':
        return LucideIcons.upload;
      case 'failed':
        return LucideIcons.cloudOff;
      case 'failed_exhausted':
        return LucideIcons.alertOctagon;
      case 'failed_missing_file':
        return LucideIcons.fileX;
      case 'failed_conflict':
      case 'failed_description':
        return LucideIcons.alertCircle;
      default:
        if (isRefusalStatus(recording.uploadStatus)) {
          return LucideIcons.alertOctagon;
        }
        return LucideIcons.smartphone;
    }
  }

  Color _uploadColor() {
    switch (recording.uploadStatus) {
      case 'uploaded':
      case 'verified':
        return colors.info;
      case 'uploading':
        return colors.accent;
      case 'failed':
      case 'failed_exhausted':
      case 'failed_missing_file':
      case 'failed_conflict':
      case 'failed_description':
        return colors.error;
      default:
        if (isRefusalStatus(recording.uploadStatus)) return colors.error;
        return colors.secondary;
    }
  }

  String _uploadLabel(AppLocalizations l10n) {
    switch (recording.uploadStatus) {
      case 'uploaded':
      case 'verified':
        return l10n.detail_uploaded;
      case 'uploading':
        if (recording.retryCount >= kMaxUploadRetries) {
          return l10n.detail_uploadStuck;
        }
        return l10n.detail_uploading;
      case 'failed':
        // Rows written by older builds, which are still in the database: the
        // engine no longer leaves anything here with its budget spent — that
        // shape is `failed_exhausted` now, and it reads the same line. The 5 is
        // deliberately a literal and not the shared constant, because it is
        // what those rows were written against, not policy that still applies.
        // Raise the ceiling, and a reference to the constant would silently
        // stop describing them.
        if (recording.retryCount >= 5) return l10n.detail_maxRetries;
        return l10n.detail_uploadFailed;
      case 'failed_exhausted':
        return l10n.detail_maxRetries;
      case 'failed_missing_file':
        return l10n.recording_statusFileMissing;
      case 'failed_conflict':
        return l10n.recording_statusNameConflict;
      case 'failed_description':
        return l10n.recording_statusDescriptionTooShort;
      default:
        if (isRefusalStatus(recording.uploadStatus)) {
          return l10n.detail_uploadFailed;
        }
        if (recording.retryCount > 0) return l10n.detail_pendingRetried;
        return l10n.detail_notSynced;
    }
  }
}

class StatusRow extends StatelessWidget {
  const StatusRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.colors,
    required this.theme,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;
  final AppColorSet colors;
  final ThemeData theme;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(RadiusScale.r8),
          ),
          child: Center(child: Icon(icon, size: 16, color: iconColor)),
        ),
        const SizedBox(width: SpacingScale.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.secondary,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
