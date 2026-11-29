// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../domain/entities/register.dart';

class RegisterSelectionStep extends StatelessWidget {
  const RegisterSelectionStep({
    super.key,
    required this.selectedRegisterId,
    required this.onSelect,
    required this.onNext,
  });

  final String? selectedRegisterId;
  final ValueChanged<Register> onSelect;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SpacingScale.s16,
            SpacingScale.s16,
            SpacingScale.s16,
            SpacingScale.s8,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.volume2,
                  size: 18,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: SpacingScale.s12),
              Expanded(
                child: Text(
                  l10n.recording_selectRegister,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s16),
          child: Text(
            l10n.recording_registerDescription,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
        const SizedBox(height: SpacingScale.s8),
        const Divider(height: 1),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(SpacingScale.s16),
            itemCount: kRegisters.length,
            separatorBuilder: (_, _) => const SizedBox(height: SpacingScale.s8),
            itemBuilder: (context, index) {
              final register = kRegisters[index];
              final isSelected = register.id == selectedRegisterId;

              return Card(
                color: isSelected ? colors.accent.withValues(alpha: 0.1) : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r16),
                  side: isSelected
                      ? BorderSide(color: colors.accent, width: 2)
                      : BorderSide.none,
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(register),
                  child: Padding(
                    padding: const EdgeInsets.all(SpacingScale.s16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            localizedRegisterName(l10n, register.name),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            LucideIcons.checkCircle,
                            color: colors.accent,
                            size: 24,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        Padding(
          padding: EdgeInsets.fromLTRB(
            SpacingScale.s16,
            SpacingScale.s16,
            SpacingScale.s16,
            AppShell.scrollPaddingFor(context),
          ),
          child: SizedBox(
            width: double.infinity,
            height: SpacingScale.s48,
            child: ElevatedButton(
              onPressed: selectedRegisterId != null ? onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: theme.colorScheme.outline.withValues(
                  alpha: 0.3,
                ),
                disabledForegroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.4,
                ),
              ),
              child: Text(l10n.common_continue),
            ),
          ),
        ),
      ],
    );
  }
}
