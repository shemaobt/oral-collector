import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';

const double _headerGap = 6;

class AccountGroup extends StatelessWidget {
  const AccountGroup({
    super.key,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  final VoidCallback onSignOut;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.profile_account),
        const SizedBox(height: _headerGap),
        RowGroup(
          children: [
            Pressable(
              onTap: onSignOut,
              child: AppRow(
                kind: AppRowKind.status,
                lead: const BrushSign(Sign.logout),
                title: l10n.profile_logOut,
              ),
            ),
            Pressable(
              onTap: onDeleteAccount,
              child: AppRow(
                kind: AppRowKind.status,
                lead: const BrushSign(Sign.trash),
                title: l10n.profile_deleteAccount,
                destructive: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
