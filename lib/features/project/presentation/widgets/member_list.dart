import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/leaving_row.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../domain/entities/project_member.dart';
import '../../presentation/notifiers/member_notifier.dart';
import 'member_tile.dart';

class MemberList extends ConsumerStatefulWidget {
  const MemberList({
    super.key,
    required this.projectId,
    required this.canManage,
    required this.onInvite,
  });

  final String projectId;
  final bool canManage;
  final VoidCallback onInvite;

  @override
  ConsumerState<MemberList> createState() => _MemberListState();
}

class _MemberListState extends ConsumerState<MemberList> {
  final _leaving = <String>{};
  var _shown = <ProjectMember>[];

  Future<void> _takeOut(ProjectMember member) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppQuestion<bool>(
      context: context,
      title: l10n.projectSettings_takeOutTitle,
      message: l10n.projectSettings_takeOutMessage(member.name),
      actionsBuilder: (ctx) => [
        AppButton(
          label: l10n.common_cancel,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        AppButton(
          label: l10n.projectSettings_takeOut,
          tone: HandCutButtonTone.danger,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;

    final notice = quickNoticeOf(context);
    final motion = context.motion;
    setState(() => _leaving.add(member.userId));
    final done = await ref
        .read(memberNotifierProvider.notifier)
        .removeMember(widget.projectId, member.userId);
    notice.show(
      done
          ? l10n.projectSettings_memberLeft(member.name)
          : l10n.projectSettings_takeOutFailed,
      tone: done ? QuickNoticeTone.calm : QuickNoticeTone.failed,
    );
    if (done) await Future<void>.delayed(motion.fast + motion.base);
    if (mounted) setState(() => _leaving.remove(member.userId));
  }

  List<ProjectMember> _withLeaving(List<ProjectMember> members) {
    final ids = {for (final m in members) m.userId};
    final kept = _shown.where(
      (m) => ids.contains(m.userId) || _leaving.contains(m.userId),
    );
    final keptIds = {for (final m in kept) m.userId};
    return [...kept, ...members.where((m) => !keptIds.contains(m.userId))];
  }

  Widget _line(String text) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: AppColors.of(context).secondary),
  );

  Widget _notListed(bool failed) {
    final l10n = AppLocalizations.of(context);
    final offline = ref.watch(
      syncNotifierProvider.select((s) => s.connectivityKnown && !s.isOnline),
    );
    if (!offline && !failed) {
      return const AppTile(padding: EdgeInsets.all(18), child: StillRows());
    }
    return AppTile(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SpacingScale.s12,
        children: [
          _line(
            offline
                ? l10n.projectSettings_teamOffline
                : l10n.projectSettings_teamLoadFailed,
          ),
          if (!offline)
            AppButton(
              label: l10n.common_retry,
              sign: Sign.again,
              tone: HandCutButtonTone.quietOnCard,
              size: HandCutButtonSize.small,
              onPressed: () => ref
                  .read(memberNotifierProvider.notifier)
                  .fetchMembers(widget.projectId),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        SectionHeader(
          title: l10n.projectSettings_team,
          trailing: widget.canManage
              ? AppButton(
                  label: l10n.common_invite,
                  sign: Sign.personPlus,
                  tone: HandCutButtonTone.quiet,
                  size: HandCutButtonSize.small,
                  onPressed: widget.onInvite,
                )
              : null,
        ),
        _card(),
      ],
    );
  }

  Widget _card() {
    final memberState = ref.watch(memberNotifierProvider);
    final me = ref.watch(authNotifierProvider.select((s) => s.currentUser?.id));
    final platformAdmin = ref.watch(isPlatformAdminProvider);
    final members = _shown = _withLeaving(memberState.members);

    if (memberState.listedFor != widget.projectId) {
      return _notListed(memberState.failedFor == widget.projectId);
    }

    if (members.every((m) => m.userId == me)) {
      return AppTile(
        padding: const EdgeInsets.all(18),
        child: _line(AppLocalizations.of(context).projectSettings_teamEmpty),
      );
    }

    return AppTile(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, member) in members.indexed)
            LeavingRow(
              key: ValueKey(member.userId),
              gone: _leaving.contains(member.userId),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (i > 0) const AppRule(),
                  MemberTile(
                    member: member,
                    isSelf: member.userId == me,
                    onRemove:
                        widget.canManage &&
                            member.userId != me &&
                            (platformAdmin || member.managerMayTakeOut)
                        ? () => _takeOut(member)
                        : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
