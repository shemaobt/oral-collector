import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/name_and_state.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../domain/entities/stats.dart';

class SubcategoryHours extends StatelessWidget {
  const SubcategoryHours({super.key, required this.genre, this.stat});

  final Genre genre;
  final GenreStat? stat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = localizedGenreName(l10n, genre.name, id: genre.id);
    final hours = Text(
      formatHoursMinutes(stat?.totalDurationSeconds ?? 0),
      style: _hoursStyle(context),
    );
    final rows = [
      for (final sub in genre.subcategories)
        _SubcategoryRow(
          name: localizedSubcategoryName(l10n, sub.name, id: sub.id),
          stat: stat?.subcategories[sub.id],
          minHeight: 60,
          air: 9,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 34),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s4),
            child: Row(
              spacing: 10,
              children: [
                BrushSign(genreSign(genre.icon), size: 18),
                Expanded(
                  child: Text(
                    name,
                    style: text.headlineLarge?.copyWith(
                      fontSize: 26,
                      height: 1,
                    ),
                  ),
                ),
                hours,
              ],
            ),
          ),
        ),
        RowGroup(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          children: rows,
        ),
      ],
    );
  }
}

class GenreHoursCard extends StatefulWidget {
  const GenreHoursCard({super.key, required this.genre, this.stat});

  final Genre genre;
  final GenreStat? stat;

  @override
  State<GenreHoursCard> createState() => _GenreHoursCardState();
}

class _GenreHoursCardState extends State<GenreHoursCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final genre = widget.genre;
    final stat = widget.stat;
    final name = localizedGenreName(l10n, genre.name, id: genre.id);
    return RowGroup(
      children: [
        Semantics(
          button: true,
          expanded: _open,
          label: name,
          value: spokenHoursMinutes(l10n, stat?.totalDurationSeconds ?? 0),
          excludeSemantics: true,
          onTap: () => setState(() => _open = !_open),
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  spacing: 10,
                  children: [
                    BrushSign(genreSign(genre.icon), size: 18),
                    Expanded(
                      child: Text(
                        name,
                        style: text.bodyLarge?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      formatHoursMinutes(stat?.totalDurationSeconds ?? 0),
                      style: _hoursStyle(context),
                    ),
                    BrushSign(
                      Sign.up,
                      size: 14,
                      color: AppColors.of(context).secondary,
                      turns: _open ? 0 : 0.5,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_open)
          for (final sub in genre.subcategories)
            _SubcategoryRow(
              name: localizedSubcategoryName(l10n, sub.name, id: sub.id),
              stat: stat?.subcategories[sub.id],
              minHeight: 58,
              air: 8,
            ),
      ],
    );
  }
}

TextStyle? _hoursStyle(BuildContext context) => Theme.of(
  context,
).textTheme.bodyLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600);

class _SubcategoryRow extends StatelessWidget {
  const _SubcategoryRow({
    required this.name,
    required this.stat,
    required this.minHeight,
    required this.air,
  });

  final String name;
  final SubcategoryStat? stat;
  final double minHeight;
  final double air;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final count = stat?.recordingCount ?? 0;
    final seconds = stat?.totalDurationSeconds ?? 0;
    final recorded = count > 0;
    final meta = recorded
        ? l10n.projectHours_recordings(count)
        : l10n.projectHours_none;
    return Semantics(
      container: true,
      label: [
        name,
        meta,
        if (recorded) spokenHoursMinutes(l10n, seconds),
      ].join(', '),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: air),
          child: NameAndState(
            name: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Text(name, style: text.bodyLarge?.copyWith(fontSize: 17)),
                Text(
                  meta,
                  style: text.bodySmall?.copyWith(
                    color: AppColors.of(context).secondary,
                  ),
                ),
              ],
            ),
            state: recorded
                ? Text(formatHoursMinutes(seconds), style: _hoursStyle(context))
                : null,
          ),
        ),
      ),
    );
  }
}
