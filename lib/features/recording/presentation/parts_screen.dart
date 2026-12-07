import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/l10n/content_l10n.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/error_helpers.dart';
import '../../../shared/utils/format.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/row_group.dart';
import '../../../shared/widgets/screen_foot.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../domain/entities/register.dart';
import 'notifiers/trim_editor_notifier.dart';
import 'notifiers/trim_editor_state.dart';
import 'notifiers/trim_player_provider.dart';
import 'widgets/part_row.dart';
import 'widgets/part_sheet.dart';

class PartsScreen extends ConsumerWidget {
  const PartsScreen({super.key, required this.recordingId});

  final String recordingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final state = ref.watch(trimEditorProvider(recordingId));
    if (state.recording == null) return const SizedBox.shrink();
    final parts = state.divisionParts;
    final kept = parts.where((p) => !p.out).length;

    return PopScope(
      canPop: !state.isSaving,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          spacing: 6,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: RoundButton.sign(
                                sign: Sign.back,
                                semanticLabel: l10n.trim_partsBack,
                                onPressed: () => popOrGo(
                                  context,
                                  '/recording/$recordingId/trim/divide',
                                ),
                                size: RoundButtonSize.small,
                                tone: RoundButtonTone.resting,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.trim_partsTitle,
                              style: text.displayMedium!.copyWith(
                                color: colors.foreground,
                              ),
                            ),
                            Text(
                              l10n.trim_partsLead,
                              style: text.bodyMedium!.copyWith(
                                fontSize: 15,
                                color: colors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      RowGroup(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final (n, part) in parts.indexed)
                            PartRow(
                              name: l10n.trim_partNumber(n + 1),
                              times:
                                  '${formatClock(state.totalDuration * part.start)}'
                                  ' – ${formatClock(state.totalDuration * part.end)}',
                              detail: part.out
                                  ? l10n.trim_partTakenOut
                                  : _classification(ref, l10n, state, part),
                              out: part.out,
                              onTap: state.isSaving
                                  ? null
                                  : () => showPartSheet(
                                      context,
                                      recordingId: recordingId,
                                      index: part.index,
                                    ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              ScreenFoot(
                children: [
                  AppButton(
                    label: l10n.trim_saveParts(kept),
                    onPressed: kept == 0 || state.isSaving
                        ? null
                        : () => unawaited(
                            _divide(context, ref, kept, parts.length - kept),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _classification(
    WidgetRef ref,
    AppLocalizations l10n,
    TrimEditorState state,
    DivisionPart part,
  ) {
    if (!state.hasOwnClassification(part.index)) {
      return l10n.trim_partSameAsRecording;
    }
    final genres = ref.read(genreNotifierProvider.notifier);
    final genreId = state.effectiveGenre(part.index);
    final subId = state.effectiveSubcategory(part.index);
    final genre = genres.getGenreName(genreId);
    final sub = subId == null ? null : genres.getSubcategoryName(subId);
    final register = getRegisterName(state.effectiveRegister(part.index));
    return [
      if (genre != null) localizedGenreName(l10n, genre, id: genreId),
      if (sub != null) localizedSubcategoryName(l10n, sub, id: subId!),
      if (register != null) localizedRegisterName(l10n, register),
    ].join(' · ');
  }

  Future<void> _divide(
    BuildContext context,
    WidgetRef ref,
    int kept,
    int out,
  ) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showAppQuestion<bool>(
      context: context,
      title: l10n.trim_divideQuestion(kept),
      message: out == 0
          ? l10n.trim_divideBody(kept)
          : l10n.trim_divideBodyTakenOut(kept, out),
      actionsBuilder: (ctx) => [
        AppButton(
          label: l10n.common_cancel,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        AppButton(
          label: l10n.trim_divide,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );
    if (yes != true || !context.mounted) return;

    unawaited(ref.read(trimPlayerProvider(recordingId)).pause());
    final outcome = await ref
        .read(trimEditorProvider(recordingId).notifier)
        .saveParts(localeTag: Localizations.localeOf(context).toString());
    if (!context.mounted) return;
    switch (outcome) {
      case TrimSaveSucceeded(:final keptCount):
        unawaited(HapticFeedback.mediumImpact());
        showQuickNotice(context, l10n.trim_dividedInto(keptCount));
        context.go('/recordings');
      case TrimSaveFailed(:final error):
        showQuickNotice(
          context,
          l10n.trim_splitError(friendlyErrorFor(error, l10n)),
          tone: QuickNoticeTone.failed,
        );
      case TrimSaveAborted() || TrimSaveStillRunning():
        break;
    }
  }
}
