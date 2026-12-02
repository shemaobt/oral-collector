import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../domain/entities/project_member.dart';
import '../notifiers/member_notifier.dart';

class _SelectAllSentinel extends ProjectMember {
  const _SelectAllSentinel()
    : super(id: '__all__', projectId: '', userId: '', email: '');
}

const selectAllMember = _SelectAllSentinel();

Future<ProjectMember?> showProjectMemberPickerSheet(
  BuildContext context, {
  required String projectId,
  ProjectMember? selected,
  bool includeAll = true,
}) {
  return showAppSheet<ProjectMember?>(
    context: context,
    isScrollControlled: true,
    scrollable: false,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => _ProjectMemberPickerSheet(
      projectId: projectId,
      selectedUserId: selected?.userId,
      includeAll: includeAll,
    ),
  );
}

class _ProjectMemberPickerSheet extends ConsumerStatefulWidget {
  const _ProjectMemberPickerSheet({
    required this.projectId,
    required this.selectedUserId,
    required this.includeAll,
  });

  final String projectId;
  final String? selectedUserId;
  final bool includeAll;

  @override
  ConsumerState<_ProjectMemberPickerSheet> createState() =>
      _ProjectMemberPickerSheetState();
}

class _ProjectMemberPickerSheetState
    extends ConsumerState<_ProjectMemberPickerSheet> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final state = ref.read(memberNotifierProvider);
      if (state.members.isEmpty) {
        ref
            .read(memberNotifierProvider.notifier)
            .fetchMembers(widget.projectId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(memberNotifierProvider);
    final myId = ref.watch(authNotifierProvider).currentUser?.id;
    final window = AppWindow.contains(context);

    final q = _query.trim().toLowerCase();
    final members = q.isEmpty
        ? state.members
        : state.members.where((m) {
            return (m.displayName ?? '').toLowerCase().contains(q) ||
                m.email.toLowerCase().contains(q);
          }).toList();
    final showAll = widget.includeAll;

    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: window ? 0 : 54),
      child: Padding(
        padding: window
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                keyboard,
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Title(),
            const SizedBox(height: 14),
            AppField(
              onCard: true,
              hint: l10n.filter_userSearchHint,
              prefixIcon: Center(
                widthFactor: 1,
                child: BrushSign(
                  Sign.search,
                  size: 18,
                  color: AppColors.of(context).secondary,
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 20),
            if (state.isLoading && state.members.isEmpty)
              const StillRows()
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    if (showAll)
                      _MemberRow(
                        last: members.isEmpty,
                        title: l10n.filter_userAll,
                        chosen: widget.selectedUserId == null,
                        onTap: () => Navigator.of(context).pop(selectAllMember),
                      ),
                    for (final (i, m) in members.indexed)
                      _MemberRow(
                        last: i == members.length - 1,
                        title: m.userId == myId && m.displayName == null
                            ? l10n.filter_userYou(m.email)
                            : m.displayName ?? m.email,
                        detail: m.displayName == null
                            ? null
                            : m.userId == myId
                            ? l10n.filter_userYou(m.email)
                            : m.email,
                        chosen: widget.selectedUserId == m.userId,
                        onTap: () => Navigator.of(context).pop(m),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.filters_sectionUser,
              style: Theme.of(
                context,
              ).textTheme.displayMedium?.copyWith(fontSize: 32, height: 1.1),
            ),
          ),
          RoundButton.sign(
            sign: Sign.plus,
            size: RoundButtonSize.small,
            turns: 0.125,
            tone: RoundButtonTone.onCard,
            semanticLabel: l10n.common_close,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.title,
    required this.chosen,
    required this.onTap,
    required this.last,
    this.detail,
  });

  final String title;
  final String? detail;
  final bool chosen;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final line = detail;
    return Semantics(
      button: true,
      selected: chosen,
      inMutuallyExclusiveGroup: true,
      label: line == null ? title : '$title, $line',
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
              child: Row(
                spacing: 14,
                children: [
                  AppChoice(chosen: chosen, onChosen: onTap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(
                          title,
                          style: text.bodyLarge?.copyWith(
                            fontSize: 17,
                            height: 1.25,
                            fontWeight: chosen
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                        if (line != null)
                          Text(
                            line,
                            style: text.bodySmall?.copyWith(
                              color: colors.secondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!last) const AppRule(),
          ],
        ),
      ),
    );
  }
}
