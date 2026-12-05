import 'dart:async';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_selector.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../user/data/user_lookup_provider.dart';
import '../../../user/data/user_search_repository.dart';
import '../notifiers/member_notifier.dart';
import 'sheet_parts.dart';

const _wait = Duration(milliseconds: 400);
const _letters = 2;
const _roles = ['member', 'manager'];

Future<bool?> showInviteSheet(
  BuildContext context, {
  required String projectId,
}) {
  return showAppSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (_) => _InviteSheet(projectId: projectId),
  );
}

class _InviteSheet extends ConsumerStatefulWidget {
  const _InviteSheet({required this.projectId});

  final String projectId;

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<UserLookup>? _found;
  int _ask = 0;
  UserLookup? _chosen;
  int _role = 0;
  bool _sending = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String text) {
    _debounce?.cancel();
    final query = text.trim();
    final ask = ++_ask;
    if (query.length >= _letters) {
      _debounce = Timer(_wait, () => _search(query, ask));
    }
    setState(() {
      if (query.length < _letters || (_found?.isEmpty ?? false)) _found = null;
    });
  }

  Future<void> _search(String query, int ask) async {
    List<UserLookup> found;
    try {
      found = await ref.read(userSearchRepositoryProvider).search(query);
    } on Exception {
      found = const [];
    }
    if (!mounted || ask != _ask) return;
    setState(() => _found = found);
  }

  void _choose(UserLookup? user) {
    _debounce?.cancel();
    _ask++;
    _query.clear();
    setState(() {
      _found = null;
      _chosen = user;
      _role = 0;
    });
  }

  Future<void> _send(UserLookup user) async {
    setState(() => _sending = true);
    final failed = AppLocalizations.of(context).invite_failed;
    final notice = quickNoticeOf(context);
    final sent = await ref
        .read(memberNotifierProvider.notifier)
        .inviteMember(
          projectId: widget.projectId,
          email: user.email,
          role: _roles[_role],
        );
    if (!mounted) return;
    if (sent) return Navigator.of(context).pop(true);
    setState(() => _sending = false);
    notice.show(failed, tone: QuickNoticeTone.failed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = _chosen;
    final window = AppWindow.contains(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return PopScope(
      canPop: !_sending,
      child: SingleChildScrollView(
        padding: window
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                keyboard > 0
                    ? keyboard + SpacingScale.s16
                    : AppShell.scrollPaddingFor(context),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SpacingScale.s12,
          children: [
            SheetTitle(
              l10n.invite_title,
              closing: _sending,
              fontSize: window ? 30 : 32,
            ),
            if (chosen == null)
              ..._finding(context, l10n)
            else
              _joining(context, l10n, chosen),
          ],
        ),
      ),
    );
  }

  List<Widget> _finding(BuildContext context, AppLocalizations l10n) {
    final found = _found;
    final window = AppWindow.contains(context);
    return [
      AppField(
        controller: _query,
        autofocus: window,
        onCard: true,
        hint: l10n.invite_nameOrEmail,
        prefixIcon: Center(
          widthFactor: 1,
          child: BrushSign(
            Sign.search,
            size: 18,
            color: AppColors.of(context).secondary,
          ),
        ),
        onChanged: _onQuery,
      ),
      if (found != null && found.isNotEmpty)
        Column(
          children: [
            for (final user in found) ...[
              Pressable(
                onTap: () => _choose(user),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 60),
                  child: _Person(user: user),
                ),
              ),
              const AppRule(),
            ],
          ],
        ),
      if (found != null && found.isEmpty) _Line(l10n.invite_nobodyFound),
      if (window)
        _Line(l10n.invite_onlyAccounts)
      else ...[
        if (_query.text.trim().length < _letters) _Line(l10n.invite_atLeastTwo),
        AppButton(label: l10n.invite_sendInvite, onPressed: null),
      ],
    ];
  }

  Widget _joining(
    BuildContext context,
    AppLocalizations l10n,
    UserLookup user,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AppLabelled(
          label: l10n.invite_who,
          child: AppTile(
            outlined: true,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: _Person(
                user: user,
                chosen: true,
                trailing: AppLink(
                  label: l10n.invite_change,
                  flush: true,
                  onPressed: _sending ? null : () => _choose(null),
                ),
              ),
            ),
          ),
        ),
        AppLabelled(
          label: l10n.invite_joinsAs,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SpacingScale.s8,
            children: [
              AppSelector(
                labels: [l10n.invite_roleMember, l10n.invite_roleManager],
                selectedIndex: _role,
                onChanged: (role) {
                  if (!_sending) setState(() => _role = role);
                },
              ),
              _Line(l10n.invite_managerCan, height: 1.4, padded: false),
            ],
          ),
        ),
        if (AppWindow.contains(context))
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 10,
            children: [
              AppButton(
                label: l10n.common_cancel,
                tone: HandCutButtonTone.quietOnCard,
                size: HandCutButtonSize.small,
                onPressed: _sending ? null : () => Navigator.of(context).pop(),
              ),
              AppButton(
                label: l10n.invite_sendInvite,
                size: HandCutButtonSize.small,
                onPressed: _sending ? null : () => _send(user),
              ),
            ],
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: SpacingScale.s8),
            child: AppButton(
              label: l10n.invite_sendInvite,
              onPressed: _sending ? null : () => _send(user),
            ),
          ),
      ],
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.user, this.chosen = false, this.trailing});

  final UserLookup user;
  final bool chosen;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = user.label;
    final named = name != user.email;
    return Row(
      spacing: 14,
      children: [
        UserAvatar(
          radius: 22,
          displayName: named ? name.trim() : null,
          email: user.email,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 1,
            children: [
              Text(
                name,
                style: text.bodyLarge?.copyWith(
                  fontSize: 17,
                  height: 1.25,
                  fontWeight: chosen ? FontWeight.w600 : null,
                ),
              ),
              if (named)
                Text(
                  user.email,
                  style: text.bodySmall?.copyWith(
                    fontSize: 13,
                    color: AppColors.of(context).secondary,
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

class _Line extends StatelessWidget {
  const _Line(this.text, {this.height, this.padded = true});

  final String text;
  final double? height;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padded
          ? const EdgeInsets.fromLTRB(2, 6, 2, SpacingScale.s8)
          : EdgeInsets.zero,
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 15,
          height: height,
          color: AppColors.of(context).secondary,
        ),
      ),
    );
  }
}
