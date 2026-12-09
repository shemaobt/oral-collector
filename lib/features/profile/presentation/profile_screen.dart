import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/config/env.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/tab_visits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/utils/sync_now.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/app_row.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/pressable.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/row_group.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../recording/presentation/widgets/finish_recording_first.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../../sync/presentation/notifiers/sync_state.dart';
import 'notifiers/profile_notifier.dart';
import 'widgets/account_group.dart';
import 'widgets/clear_cache_notice.dart';
import 'widgets/delete_account_question.dart';
import 'widgets/device_group.dart';
import 'widgets/device_space_group.dart';
import 'widgets/edit_name_question.dart';
import 'widgets/profile_header.dart';
import 'widgets/send_group.dart';
import 'widgets/sign_out_warning.dart';

const double _pageGap = 18;
const double _webGap = 22;
const double _webColumn = 720;

@Preview(name: 'Profile Screen', wrapper: previewWrapper)
Widget profileScreenPreview() => const ProfileScreen();

final appVersionProvider = Provider<String>((_) => Env.appVersion);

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
  void refreshOnReturn() => ref.invalidate(deviceSpaceProvider);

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
    } catch (_) {
      if (mounted) {
        showQuickNotice(
          context,
          AppLocalizations.of(context).profile_photoFailed,
          tone: QuickNoticeTone.failed,
        );
      }
    }
  }

  Future<void> _showEditNameDialog() async {
    final user = ref.read(authNotifierProvider).currentUser;
    final newName = await askName(context, current: user?.displayName ?? '');

    if (newName != null && newName.isNotEmpty && mounted) {
      final saved = await ref
          .read(profileNotifierProvider.notifier)
          .updateDisplayName(newName);
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showQuickNotice(
          context,
          saved ? l10n.profile_nameUpdated : l10n.error_profileUpdateFailed,
          tone: saved ? QuickNoticeTone.calm : QuickNoticeTone.failed,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final (:wifiOnly, :autoRemove) = ref.watch(
      syncNotifierProvider.select(
        (s) => (
          wifiOnly: s.autoUploadWifiOnly,
          autoRemove: s.autoRemoveAfterUpload,
        ),
      ),
    );
    final profileState = ref.watch(profileNotifierProvider);

    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final user = authState.currentUser;

    final syncSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Consumer(
          builder: (_, sendRef, _) => SendGroup(
            syncState: sendRef.watch(syncNotifierProvider),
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
                      autoRemoveAfterUpload: autoRemove,
                    ),
                  );
            },
          ),
        ),
        const SizedBox(height: SpacingScale.s24),
        DeviceSpaceGroup(
          autoRemove: autoRemove,
          onAutoRemoveChanged: (value) {
            ref
                .read(syncNotifierProvider.notifier)
                .updateSettings(
                  SyncSettings(
                    autoUploadWifiOnly: wifiOnly,
                    autoRemoveAfterUpload: value,
                  ),
                );
          },
          onFreeUp: () => _showClearCacheConfirmation(context),
        ),
      ],
    );

    final isAdmin = ref.watch(isPlatformAdminProvider);
    final onWeb = ref.watch(isWebPlatformProvider);

    final header = ProfileHeader(
      user: user,
      uploadShare: profileState.uploadShare,
      colors: colors,
      theme: theme,
      onPickAvatar: _pickAndUploadAvatar,
      onEditName: _showEditNameDialog,
      administers: onWeb && isAdmin,
    );

    final appVersion = ref.watch(appVersionProvider);
    final version = appVersion.isEmpty
        ? null
        : Text(
            l10n.profile_version(appVersion),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.secondary),
          );

    final accountSection = AccountGroup(
      onSignOut: () => signOut(context, ref),
      onDeleteAccount: () => deleteAccount(context, ref),
    );

    if (onWeb) {
      return _WebPage(
        header: header,
        administers: isAdmin,
        account: accountSection,
        version: version,
      );
    }

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                SpacingScale.s16,
                6,
                SpacingScale.s16,
                SpacingScale.s40 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 1000 : 800),
                  child: Column(
                    children: [
                      const _BackRow(),
                      const SizedBox(height: _pageGap),
                      header,
                      const SizedBox(height: _pageGap),
                      if (isAdmin) ...[
                        const _AdminSection(),
                        const SizedBox(height: SpacingScale.s24),
                      ],
                      if (isWide) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  syncSection,
                                  const SizedBox(height: SpacingScale.s24),
                                  const DeviceGroup(),
                                  const SizedBox(height: SpacingScale.s24),
                                ],
                              ),
                            ),
                            const SizedBox(width: SpacingScale.s24),
                            Expanded(child: accountSection),
                          ],
                        ),
                      ] else ...[
                        syncSection,
                        const SizedBox(height: SpacingScale.s24),
                        const DeviceGroup(),
                        const SizedBox(height: SpacingScale.s24),
                        accountSection,
                      ],
                      if (version != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: _pageGap + SpacingScale.s4,
                          ),
                          child: version,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showClearCacheConfirmation(BuildContext context) async {
    final notice = quickNoticeOf(context);
    final l10n = AppLocalizations.of(context);

    final confirmed = await showAppQuestion<bool>(
      context: context,
      title: l10n.profile_clearCacheTitle,
      message: l10n.profile_clearCacheMessage,
      actionsBuilder: (ctx) => [
        AppButton(
          label: l10n.common_cancel,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        AppButton(
          label: l10n.profile_freeUp,
          tone: HandCutButtonTone.danger,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );

    if (confirmed == true && mounted) {
      final kept = await ref
          .read(profileNotifierProvider.notifier)
          .clearCacheAndRefresh();
      if (mounted) showClearCacheResultNotice(notice, l10n, kept);
    }
  }
}

class _WebPage extends StatelessWidget {
  const _WebPage({
    required this.header,
    required this.administers,
    required this.account,
    required this.version,
  });

  final Widget header;
  final bool administers;
  final Widget account;
  final Widget? version;

  @override
  Widget build(BuildContext context) {
    final besideMenu =
        MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          besideMenu ? 28 : SpacingScale.s20,
          MediaQuery.paddingOf(context).top + 20,
          besideMenu ? 12 : SpacingScale.s20,
          AppShell.scrollPaddingFor(context),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _webColumn),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _webGap,
              children: [
                if (besideMenu)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SpacingScale.s4,
                    ),
                    child: Text(
                      AppLocalizations.of(context).nav_profile,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  )
                else
                  const _BackRow(),
                header,
                if (administers && !besideMenu) const _AdminSection(),
                const DeviceGroup(),
                account,
                ?version,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminSection extends ConsumerWidget {
  const _AdminSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.profile_administration),
        const SizedBox(height: 6),
        RowGroup(
          children: [
            Pressable(
              onTap: () => openScreen<void>(context, ref, '/admin'),
              child: AppRow(
                kind: AppRowKind.status,
                lead: const BrushSign(Sign.shield),
                title: l10n.profile_adminDashboard,
                detail: l10n.profile_adminSubtitle,
                state: BrushSign(
                  Sign.next,
                  size: 14,
                  color: AppColors.of(context).secondary,
                ),
              ),
            ),
          ],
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
