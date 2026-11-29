import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/genre_colors.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../project/domain/entities/stats.dart';
import '../../../recording/domain/entities/classification.dart';

const double _barGap = 3;
const double _minPart = 6;
const _discTones = [DiscTone.g1, DiscTone.g2, DiscTone.g3, DiscTone.g4];

class GenresHoursCard extends StatelessWidget {
  const GenresHoursCard({
    super.key,
    required this.genres,
    required this.stats,
    required this.totalSeconds,
    this.padding = EdgeInsets.zero,
  });

  final List<Genre> genres;
  final Map<String, GenreStat> stats;
  final double totalSeconds;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final shown = [
      for (final g in genres)
        if (g.id != kUnclassifiedGenreId) g,
    ];
    final seconds = [
      for (final g in shown) stats[g.id]?.totalDurationSeconds ?? 0.0,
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
            trailing: shown.isEmpty
                ? null
                : Text(formatHoursMinutes(totalSeconds), style: hoursStyle),
          ),
          if (shown.isEmpty)
            AppTile(
              padding: const EdgeInsets.all(18),
              child: Text(
                l10n.home_noGenres,
                style: text.bodyLarge?.copyWith(color: colors.secondary),
              ),
            )
          else
            AppTile(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ShareBar(seconds: seconds),
                  const SizedBox(height: 8),
                  for (var i = 0; i < shown.length; i++)
                    _GenreHoursRow(
                      name: localizedGenreName(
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
        ],
      ),
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.seconds});

  final List<double> seconds;

  @override
  Widget build(BuildContext context) {
    final tones = GenreColors.of(context).tones;
    return SizedBox(
      height: 12,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final widths = _shareWidths(
            seconds,
            constraints.maxWidth - _barGap * (seconds.length - 1),
          );
          return Row(
            spacing: _barGap,
            children: [
              for (var i = 0; i < widths.length; i++)
                SizedBox(
                  width: widths[i],
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tones[i % tones.length].disc,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

List<double> _shareWidths(List<double> seconds, double width) {
  final total = seconds.fold(0.0, (a, b) => a + b);
  final shares = total == 0
      ? List.filled(seconds.length, 1 / seconds.length)
      : [for (final s in seconds) s / total];
  final floored = [for (final s in shares) s * width < _minPart];
  final rest = width - _minPart * floored.where((f) => f).length;
  final restShare = [
    for (var i = 0; i < shares.length; i++)
      if (!floored[i]) shares[i],
  ].fold(0.0, (a, b) => a + b);
  return [
    for (var i = 0; i < shares.length; i++)
      floored[i] ? _minPart : rest * shares[i] / restShare,
  ];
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
  final double seconds;
  final TextStyle? hoursStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nameStyle = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w500);
    return Semantics(
      label: '$name, ${spokenHoursMinutes(l10n, seconds)}',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            spacing: 14,
            children: [
              AppDisc(size: DiscSize.small, tone: tone, child: BrushSign(sign)),
              Expanded(child: Text(name, style: nameStyle)),
              Text(formatHoursMinutes(seconds), style: hoursStyle),
            ],
          ),
        ),
      ),
    );
  }
}
