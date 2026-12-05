import 'dart:async';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../user/data/user_lookup_provider.dart';
import '../../../user/data/user_search_repository.dart';
import 'sheet_parts.dart';

const _wait = Duration(milliseconds: 400);
const _letters = 2;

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
    } else {
      _found = null;
    }
    setState(() {});
  }

  Future<void> _search(String query, int ask) async {
    final found = await ref.read(userSearchRepositoryProvider).search(query);
    if (!mounted || ask != _ask) return;
    setState(() => _found = found);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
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
          SheetTitle(l10n.invite_title, closing: false),
          ..._finding(context, l10n),
        ],
      ),
    );
  }

  List<Widget> _finding(BuildContext context, AppLocalizations l10n) {
    final found = _found ?? const [];
    return [
      AppField(
        controller: _query,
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
      if (found.isNotEmpty)
        Column(
          children: [
            for (final user in found) ...[
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 60),
                child: _Person(user: user),
              ),
              const AppRule(),
            ],
          ],
        ),
      if (_query.text.trim().length < _letters) _Line(l10n.invite_atLeastTwo),
      AppButton(label: l10n.invite_sendInvite, onPressed: null),
    ];
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.user});

  final UserLookup user;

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
                style: text.bodyLarge?.copyWith(fontSize: 17, height: 1.25),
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
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, SpacingScale.s8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 15,
          color: AppColors.of(context).secondary,
        ),
      ),
    );
  }
}
