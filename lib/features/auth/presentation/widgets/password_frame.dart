import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/entrance_glass.dart';

class PasswordFrame extends StatelessWidget {
  const PasswordFrame({super.key, required this.card});

  static const double cardWidth = 420;

  static bool isWide(BuildContext context) =>
      MediaQuery.of(context).size.width >= AppShell.wideBreakpoint;

  final Widget card;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(SpacingScale.s16),
          child: Row(
            spacing: SpacingScale.s28,
            children: [
              const EntrancePhotoPanel(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: cardWidth),
                      child: AppTile(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: SpacingScale.s24,
                        ),
                        child: card,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BackToSignIn extends StatelessWidget {
  const BackToSignIn({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      child: AppLink(
        label: AppLocalizations.of(context).auth_backToSignIn,
        onPressed: () => context.go('/login'),
      ),
    );
  }
}
