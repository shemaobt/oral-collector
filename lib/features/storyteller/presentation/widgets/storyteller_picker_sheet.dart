import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/person_row.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/status_banner.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../domain/entities/storyteller.dart';
import '../notifiers/project_storytellers_notifier.dart';
import '../notifiers/recent_storytellers.dart';

String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.first.isEmpty) return '';
  final last = words.length > 1 ? words.last.characters.first : '';
  return (words.first.characters.first + last).toUpperCase();
}

bool _matches(Storyteller s, String query) =>
    s.name.toLowerCase().contains(query) ||
    (s.location ?? '').toLowerCase().contains(query) ||
    (s.dialect ?? '').toLowerCase().contains(query);

class NewStorytellerRequest {
  const NewStorytellerRequest();
}

class StorytellerPickerSheet extends ConsumerStatefulWidget {
  const StorytellerPickerSheet({
    super.key,
    required this.projectId,
    required this.showAddNew,
    this.chosenId,
  });

  final String projectId;
  final bool showAddNew;
  final String? chosenId;

  @override
  ConsumerState<StorytellerPickerSheet> createState() =>
      _StorytellerPickerSheetState();
}

class _StorytellerPickerSheetState
    extends ConsumerState<StorytellerPickerSheet> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final state = ref.read(projectStorytellersNotifierProvider);
      if (state.projectId != widget.projectId || state.storytellers.isEmpty) {
        ref
            .read(projectStorytellersNotifierProvider.notifier)
            .fetch(widget.projectId);
      }
    });
  }

  Future<void> _addNew() async {
    if (AppWindow.contains(context)) {
      Navigator.of(context).pop(const NewStorytellerRequest());
      return;
    }
    final created = await context.push<Storyteller>(
      '/new-storyteller/${widget.projectId}',
    );
    if (created != null && mounted) Navigator.of(context).pop(created);
  }

  PersonRow _row(Storyteller s) => PersonRow(
    key: ValueKey(s.id),
    name: s.name,
    initials: _initials(s.name),
    place: s.location,
    chosen: s.id == widget.chosenId,
    onTap: () => Navigator.of(context).pop(s),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final state = ref.watch(projectStorytellersNotifierProvider);
    final isOnline = ref.watch(syncNotifierProvider.select((s) => s.isOnline));
    final recentIds = [
      for (final s in ref.watch(recentStorytellersProvider).valueOrNull ?? [])
        s.id,
    ];

    ref.listen<bool>(syncNotifierProvider.select((s) => s.isOnline), (
      prev,
      next,
    ) {
      if (next && prev == false) {
        ref
            .read(projectStorytellersNotifierProvider.notifier)
            .fetch(widget.projectId);
      }
    });

    final scoped = state.storytellers
        .where((s) => s.projectId == widget.projectId)
        .toList();
    final query = _query.toLowerCase().trim();
    final found = [
      for (final s in scoped)
        if (_matches(s, query)) s,
    ];
    final recent = [
      for (final id in recentIds) ...scoped.where((s) => s.id == id),
    ];
    final others = [
      for (final s in scoped)
        if (!recentIds.contains(s.id)) s,
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: AppWindow.contains(context)
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                SpacingScale.s16 + MediaQuery.viewInsetsOf(context).bottom,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.storyteller_title,
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(fontSize: 32, height: 1.1),
                    ),
                  ),
                  RoundButton.sign(
                    sign: Sign.plus,
                    size: RoundButtonSize.small,
                    turns: 0.125,
                    tone: RoundButtonTone.onCard,
                    semanticLabel: l10n.common_close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            AppField(
              onCard: true,
              hint: l10n.storyteller_searchByNameOrPlace,
              prefixIcon: Center(
                widthFactor: 1,
                child: BrushSign(
                  Sign.search,
                  size: 18,
                  color: colors.secondary,
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            if (state.storytellers.isEmpty && !isOnline)
              Padding(
                padding: const EdgeInsets.only(top: SpacingScale.s12),
                child: StatusBanner(
                  sign: Sign.offline,
                  text: l10n.storyteller_offlineNoCache,
                  margin: EdgeInsets.zero,
                ),
              )
            else if (state.isLoading && scoped.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: SpacingScale.s24),
                child: StillRows(),
              )
            else if (query.isNotEmpty)
              ...found.map(_row)
            else ...[
              if (recent.isNotEmpty) ...[
                const SizedBox(height: SpacingScale.s12),
                SectionHeader(title: l10n.storyteller_recent),
                ...recent.map(_row),
              ],
              if (others.isNotEmpty) ...[
                const SizedBox(height: 18),
                SectionHeader(title: l10n.storyteller_all),
                ...others.map(_row),
              ],
            ],
            if (widget.showAddNew) ...[
              const SizedBox(height: SpacingScale.s12),
              AppButton(
                label: l10n.storyteller_newOne,
                sign: Sign.plus,
                tone: HandCutButtonTone.quietOnCard,
                onPressed: _addNew,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
