import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/genre_colors.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_share_bar.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/name_and_state.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../project/domain/entities/stats.dart';
import '../../../recording/domain/entities/classification.dart';

const double _cardSide = 18;
const _discTones = [DiscTone.g1, DiscTone.g2, DiscTone.g3, DiscTone.g4];

class GenresHoursCard extends StatelessWidget {
  const GenresHoursCard({
    super.key,
    required this.genres,
    required this.stats,
    required this.totalSeconds,
    this.padding = EdgeInsets.zero,
    this.fill = false,
  });

  final List<Genre> genres;
  final Map<String, GenreStat>? stats;
  final double totalSeconds;
  final EdgeInsetsGeometry padding;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final tones = GenreColors.of(context).tones;
    final text = Theme.of(context).textTheme;
    final shown = [
      for (final g in genres)
        if (g.id != kUnclassifiedGenreId) g,
    ];
    final known = stats;
    final seconds = [
      for (final g in shown)
        known == null ? null : known[g.id]?.totalDurationSeconds ?? 0.0,
    ];
    final hoursStyle = text.bodyLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SectionHeader(
            title: l10n.home_genres,
            trailing: shown.isEmpty || known == null
                ? null
                : Text(formatHoursMinutes(totalSeconds), style: hoursStyle),
          ),
          Flexible(
            flex: fill ? 1 : 0,
            fit: FlexFit.tight,
            child: shown.isEmpty
                ? AppTile(
                    padding: const EdgeInsets.all(_cardSide),
                    child: Text(
                      l10n.home_noGenres,
                      style: text.bodyLarge?.copyWith(color: colors.secondary),
                    ),
                  )
                : AppTile(
                    padding: const EdgeInsets.fromLTRB(
                      _cardSide,
                      SpacingScale.s16,
                      _cardSide,
                      SpacingScale.s8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppShareBar(
                          parts: known == null
                              ? [AppSharePart(0, colors.border)]
                              : [
                                  for (final (i, value)
                                      in seconds.nonNulls.indexed)
                                    AppSharePart(
                                      value,
                                      tones[i % _discTones.length].disc,
                                    ),
                                ],
                        ),
                        const SizedBox(height: SpacingScale.s8),
                        for (var i = 0; i < shown.length; i++)
                          _GenreHoursRow(
                            name: localizedGenreHeadingName(
                              l10n,
                              shown[i].name,
                              id: shown[i].id,
                            ),
                            sign: genreSign(shown[i].icon),
                            tone: _discTones[i % _discTones.length],
                            seconds: seconds[i],
                            hoursStyle: hoursStyle,
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _GenreHoursRow extends StatelessWidget {
  const _GenreHoursRow({
    required this.name,
    required this.sign,
    required this.tone,
    required this.seconds,
    required this.hoursStyle,
  });

  final String name;
  final Sign sign;
  final DiscTone tone;
  final double? seconds;
  final TextStyle? hoursStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nameStyle = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w500);
    final seconds = this.seconds;
    return Semantics(
      label: seconds == null
          ? name
          : '$name, ${spokenHoursMinutes(l10n, seconds)}',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: SpacingScale.s40),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SpacingScale.s4),
          child: Row(
            spacing: 14,
            children: [
              AppDisc(size: DiscSize.small, tone: tone, child: BrushSign(sign)),
              Expanded(
                child: NameAndState(
                  name: Text(name, style: nameStyle),
                  state: seconds == null
                      ? null
                      : Text(formatHoursMinutes(seconds), style: hoursStyle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
