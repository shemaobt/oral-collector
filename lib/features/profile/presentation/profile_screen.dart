// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/l10n/supported_locales.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/tab_visits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/utils/format.dart';
import '../../../shared/utils/sync_now.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/icon_box.dart';
import '../../../shared/widgets/locale_picker_sheet.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../invite/presentation/answer_invite.dart';
import '../../invite/presentation/notifiers/invite_notifier.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../recording/presentation/widgets/finish_recording_first.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../../sync/presentation/notifiers/sync_state.dart';
import 'notifiers/profile_notifier.dart';
import 'widgets/clear_cache_notice.dart';
import 'widgets/invitations_section.dart';
import 'widgets/profile_header.dart';
import 'widgets/quick_stats_row.dart';
import 'widgets/recording_settings_card.dart';
import 'widgets/send_group.dart';
import 'widgets/sign_out_warning.dart';
import 'widgets/sync_settings_card.dart';

const double _pageGap = 18;

@Preview(name: 'Profile Screen', wrapper: previewWrapper)
Widget profileScreenPreview() => const ProfileScreen();

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with RefreshOnReturn {
  @override
  ShellTab get tab => ShellTab.profile;

  @override
  void refreshOnReturn() => _refresh();

  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  void _refresh() {
    ref.read(profileNotifierProvider.notifier).loadStorageUsed();
    if (ref.read(syncNotifierProvider).isOnline) {
      ref.read(inviteNotifierProvider.notifier).fetchInvites();
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    try {
      final success = await ref
          .read(profileNotifierProvider.notifier)
          .pickAndUploadAvatar();
      if (success && mounted) {
        showQuickNotice(
          context,
          AppLocalizations.of(context).profile_photoUpdated,
        );
      }
    } catch (e) {
      if (mounted) {
        showErrorNotice(context, e);
      }
    }
  }

  Future<void> _showEditNameDialog() async {
    final user = ref.read(authNotifierProvider).currentUser;
    final controller = TextEditingController(text: user?.displayName ?? '');
    final colors = AppColors.of(context);

    final l10n = AppLocalizations.of(context);
    final newName = await showAppDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profile_editName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.profile_nameHint,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (value) => Navigator.of(ctx).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            style: FilledButton.styleFrom(backgroundColor: colors.accent),
            child: Text(l10n.common_save),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty && mounted) {
      await ref
          .read(profileNotifierProvider.notifier)
          .updateDisplayName(newName);
      if (mounted) {
        showQuickNotice(
          context,
          AppLocalizations.of(context).profile_nameUpdated,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final syncState = ref.watch(syncNotifierProvider);
    final inviteState = ref.watch(inviteNotifierProvider);
    final profileState = ref.watch(profileNotifierProvider);

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) {
        ref.read(inviteNotifierProvider.notifier).fetchInvites();
      }
    });

    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final user = authState.currentUser;

    final invitationsWidget = InvitationsSection(
      inviteState: inviteState,
      onAccept: (invite) => acceptInvite(context, ref, invite),
      onDecline: (invite) => declineInvite(context, ref, invite),
      onRefresh: () {
        ref.read(inviteNotifierProvider.notifier).fetchInvites();
      },
    );

    final currentLocale = ref.watch(localeProvider);
    final currentCode = currentLocale?.languageCode ?? 'en';
    final currentLocaleName = localeNativeNames[currentCode] ?? currentCode;

    final syncSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SendGroup(
          syncState: syncState,
          onSendNow: () {
            if (refusedWhileRecording(context, ref)) return;
            syncNowWithFeedback(context, ref);
          },
          onWifiOnlyChanged: (value) {
            ref
                .read(syncNotifierProvider.notifier)
                .updateSettings(
                  SyncSettings(
                    autoUploadWifiOnly: value,
                    autoRemoveAfterUpload: syncState.autoRemoveAfterUpload,
                  ),
                );
          },
        ),
        const SizedBox(height: SpacingScale.s24),
        SectionHeader(title: l10n.profile_syncStorage),
        const SizedBox(height: SpacingScale.s8),
        SyncSettingsCard(
          syncState: syncState,
          theme: theme,
          colors: colors,
          onAutoRemoveChanged: (value) {
            ref
                .read(syncNotifierProvider.notifier)
                .updateSettings(
                  SyncSettings(
                    autoUploadWifiOnly: syncState.autoUploadWifiOnly,
                    autoRemoveAfterUpload: value,
                  ),
                );
          },
          onClearCache: () => _showClearCacheConfirmation(context),
        ),
      ],
    );

    final showAdmin =
        ref.read(isWebPlatformProvider) && ref.read(isPlatformAdminProvider);

    final accountSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.profile_account),
        const SizedBox(height: SpacingScale.s8),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RadiusScale.r16),
          ),
          child: Column(
            children: [
              ListTile(
                leading: IconBox(icon: LucideIcons.logOut, color: colors.error),
                title: Text(
                  l10n.profile_logOut,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => signOut(context, ref),
              ),
              const Divider(height: 1),
              ListTile(
                leading: IconBox(icon: LucideIcons.trash2, color: colors.error),
                title: Text(
                  l10n.profile_deleteAccount,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _showDeleteAccountDialog(context),
              ),
            ],
          ),
        ),
      ],
    );

    final onPhone = !ref.watch(isWebPlatformProvider);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;

          return SingleChildScrollView(
            padding: onPhone
                ? EdgeInsets.fromLTRB(
                    SpacingScale.s16,
                    MediaQuery.of(context).padding.top + 6,
                    SpacingScale.s16,
                    SpacingScale.s40,
                  )
                : EdgeInsets.fromLTRB(
                    SpacingScale.s20,
                    MediaQuery.of(context).padding.top + 8,
                    SpacingScale.s20,
                    AppShell.scrollPaddingFor(context),
                  ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 1000 : 800),
                child: Column(
                  children: [
                    if (onPhone) ...[
                      const _BackRow(),
                      const SizedBox(height: _pageGap),
                    ],
                    ProfileHeader(
                      user: user,
                      isUploadingAvatar: profileState.isUploadingAvatar,
                      colors: colors,
                      theme: theme,
                      onPickAvatar: _pickAndUploadAvatar,
                      onEditName: _showEditNameDialog,
                    ),
                    SizedBox(height: onPhone ? _pageGap : SpacingScale.s24),
                    QuickStatsRow(
                      storageLabel: formatFileSize(
                        ref.read(profileNotifierProvider).storageUsedBytes,
                        locale: l10n.localeName,
                      ),
                      isOnline: syncState.isOnline,
                      pendingCount: syncState.pendingCount,
                      colors: colors,
                      theme: theme,
                    ),
                    const SizedBox(height: SpacingScale.s28),
                    invitationsWidget,
                    const SizedBox(height: SpacingScale.s24),
                    _LanguageSection(localeName: currentLocaleName),
                    const SizedBox(height: SpacingScale.s24),
                    if (isWide) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                const _RecordingSettingsSection(),
                                const SizedBox(height: SpacingScale.s24),
                                syncSection,
                                const SizedBox(height: SpacingScale.s24),
                                if (showAdmin) ...[
                                  const _AdminSection(),
                                  const SizedBox(height: SpacingScale.s24),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: SpacingScale.s24),
                          Expanded(
                            child: Column(
                              children: [
                                const _AboutSection(),
                                const SizedBox(height: SpacingScale.s24),
                                accountSection,
                              ],
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const _RecordingSettingsSection(),
                      const SizedBox(height: SpacingScale.s24),
                      syncSection,
                      const SizedBox(height: SpacingScale.s24),
                      const _AboutSection(),
                      const SizedBox(height: SpacingScale.s24),
                      if (showAdmin) ...[
                        const _AdminSection(),
                        const SizedBox(height: SpacingScale.s24),
                      ],
                      accountSection,
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    if (refusedWhileRecording(context, ref)) return;
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);

    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profile_deleteAccount),
        content: Text(l10n.profile_deleteAccountWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: colors.error),
            child: Text(l10n.profile_deleteAccountConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final router = GoRouter.of(context);
    final controller = TextEditingController();
    final finalConfirm = await showAppDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.profile_deleteAccountConfirm),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.profile_typeDelete),
              const SizedBox(height: SpacingScale.s12),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.profile_typeDeleteWord,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () {
                final expected = l10n.profile_typeDeleteWord.toUpperCase();
                if (controller.text.trim().toUpperCase() == expected) {
                  Navigator.of(ctx).pop(true);
                }
              },
              style: FilledButton.styleFrom(backgroundColor: colors.error),
              child: Text(l10n.common_delete),
            ),
          ],
        );
      },
    );

    if (finalConfirm == true && context.mounted) {
      await ref.read(authNotifierProvider.notifier).deleteAccount();
      if (context.mounted) router.go('/login');
    }
  }

  Future<void> _showClearCacheConfirmation(BuildContext context) async {
    final notice = quickNoticeOf(context);
    final l10n = AppLocalizations.of(context);

    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profile_clearCacheTitle),
        content: Text(l10n.profile_clearCacheMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.of(context).error,
            ),
            child: Text(l10n.common_clear),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final kept = await ref
          .read(profileNotifierProvider.notifier)
          .clearCacheAndRefresh();
      if (mounted) showClearCacheResultNotice(notice, l10n, kept);
    }
  }
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection({required this.localeName});

  final String localeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.profile_language),
        const SizedBox(height: SpacingScale.s8),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RadiusScale.r16),
          ),
          child: ListTile(
            leading: const IconBox(icon: LucideIcons.globe),
            title: Text(localeName),
            trailing: Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: colors.secondary,
            ),
            onTap: () {
              showAppSheet(
                context: context,
                isScrollControlled: true,
                useRootNavigator: true,
                scrollable: false,
                constraints: const BoxConstraints(maxWidth: 600),
                builder: (_) => const LocalePickerSheet(),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RecordingSettingsSection extends StatelessWidget {
  const _RecordingSettingsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.recording_recordingStep),
        const SizedBox(height: SpacingScale.s8),
        RecordingSettingsCard(theme: theme, colors: colors),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.profile_about),
        const SizedBox(height: SpacingScale.s8),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RadiusScale.r16),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const IconBox(icon: LucideIcons.info),
                title: Text(l10n.profile_appVersion),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SpacingScale.s8,
                    vertical: SpacingScale.s4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.foreground.withValues(
                      alpha: isDark ? 0.1 : 0.06,
                    ),
                    borderRadius: BorderRadius.circular(RadiusScale.r8),
                  ),
                  child: Text(
                    '1.0.0',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const IconBox(icon: LucideIcons.heart),
                title: Text(l10n.profile_byShema),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminSection extends ConsumerWidget {
  const _AdminSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.profile_administration),
        const SizedBox(height: SpacingScale.s8),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RadiusScale.r16),
          ),
          child: ListTile(
            leading: const IconBox(icon: LucideIcons.layoutDashboard),
            title: Text(l10n.profile_adminDashboard),
            subtitle: Text(l10n.profile_adminSubtitle),
            trailing: Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: colors.secondary,
            ),
            onTap: () => openScreen<void>(context, ref, '/admin'),
          ),
        ),
      ],
    );
  }
}

class _BackRow extends StatelessWidget {
  const _BackRow();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
          child: RoundButton.sign(
            sign: Sign.back,
            semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => popOrGo(context, '/home'),
            size: RoundButtonSize.small,
            tone: RoundButtonTone.resting,
          ),
        ),
      ),
    );
  }
}
