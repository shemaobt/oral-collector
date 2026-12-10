import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/leaving_row.dart';
import '../../../invite/domain/entities/invite.dart';
import '../../../invite/presentation/answer_invite.dart' as answer;
import '../../../invite/presentation/notifiers/invite_notifier.dart';

class InvitationCards extends ConsumerStatefulWidget {
  const InvitationCards({super.key});

  @override
  ConsumerState<InvitationCards> createState() => _InvitationCardsState();
}

class _InvitationCardsState extends ConsumerState<InvitationCards> {
  final _leaving = <String, Invite>{};
  var _shown = <Invite>[];

  Future<void> _answer(
    Invite invite,
    Future<bool> Function(BuildContext, WidgetRef, Invite) reply,
  ) async {
    final motion = context.motion;
    setState(() => _leaving[invite.id] = invite);
    final done = await reply(context, ref, invite);
    if (done) await Future<void>.delayed(motion.fast + motion.base);
    if (mounted) setState(() => _leaving.remove(invite.id));
  }

  List<Invite> _withLeaving(List<Invite> invites) {
    final ids = {for (final i in invites) i.id};
    final kept = _shown.where(
      (i) => ids.contains(i.id) || _leaving.containsKey(i.id),
    );
    final keptIds = {for (final i in kept) i.id};
    return [...kept, ...invites.where((i) => !keptIds.contains(i.id))];
  }

  @override
  Widget build(BuildContext context) {
    final invites = ref.watch(inviteNotifierProvider.select((s) => s.invites));
    _shown = _withLeaving(invites);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, invite) in _shown.indexed)
          LeavingRow(
            key: ValueKey(invite.id),
            gone: _leaving.containsKey(invite.id),
            child: Padding(
              padding: EdgeInsets.only(top: i == 0 ? 18 : SpacingScale.s12),
              child: InvitationCard(
                invite: invite,
                onAccept: () => _answer(invite, answer.acceptInvite),
                onDecline: () => _answer(invite, answer.declineInvite),
              ),
            ),
          ),
      ],
    );
  }
}

class InvitationCard extends StatelessWidget {
  const InvitationCard({
    super.key,
    required this.invite,
    required this.onAccept,
    required this.onDecline,
  });

  final Invite invite;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AppTile(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: SpacingScale.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              const AppDisc(tone: DiscTone.onCard, child: BrushSign(Sign.mail)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      invite.projectName,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      invite.role == 'manager'
                          ? l10n.home_inviteAsManager
                          : l10n.home_inviteAsMember,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.of(context).secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            spacing: SpacingScale.s12,
            runSpacing: SpacingScale.s12,
            children: [
              AppButton(
                label: l10n.profile_accept,
                size: HandCutButtonSize.small,
                onPressed: onAccept,
              ),
              AppButton(
                label: l10n.profile_decline,
                size: HandCutButtonSize.small,
                tone: HandCutButtonTone.quietOnCard,
                onPressed: onDecline,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
