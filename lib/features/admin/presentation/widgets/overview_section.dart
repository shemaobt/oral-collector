import 'package:flutter/widgets.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/clay_bar.dart';
import '../../../../shared/widgets/stat_tile.dart';
import '../../domain/entities/admin_stats.dart';

const double _gap = SpacingScale.s12;
const _dash = '—';

class OverviewSection extends StatelessWidget {
  const OverviewSection({super.key, this.stats, this.unknown = false});

  final AdminStats? stats;
  final bool unknown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final held = stats;
    if (held == null && !unknown) return const _StillNumbers();
    final seconds = held?.totalDurationSeconds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        _Pair(
          _count(held?.totalProjects, l10n.admin_totalProjects),
          _count(held?.totalLanguages, l10n.admin_languages),
        ),
        _Pair(
          _count(held?.totalRecordings, l10n.admin_recordings),
          _count(held?.activeUsers, l10n.admin_activeUsers),
        ),
        StatTile(
          value: seconds == null ? _dash : formatHoursMinutes(seconds),
          label: l10n.admin_totalHours,
          semanticLabel: seconds == null
              ? null
              : '${spokenHoursMinutes(l10n, seconds)} ${l10n.admin_totalHours}',
        ),
      ],
    );
  }

  Widget _count(int? count, String label) =>
      StatTile(value: '${count ?? _dash}', label: label);
}

class _Pair extends StatelessWidget {
  const _Pair(this.start, this.end);

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        Expanded(child: start),
        Expanded(child: end),
      ],
    ),
  );
}

class _StillNumbers extends StatelessWidget {
  const _StillNumbers();

  @override
  Widget build(BuildContext context) {
    const row = Row(
      spacing: _gap,
      children: [
        Expanded(child: _StillNumber()),
        Expanded(child: _StillNumber()),
      ],
    );
    return Semantics(
      container: true,
      image: true,
      label: AppLocalizations.of(context).common_loading,
      excludeSemantics: true,
      child: const Column(spacing: _gap, children: [row, row]),
    );
  }
}

class _StillNumber extends StatelessWidget {
  const _StillNumber();

  @override
  Widget build(BuildContext context) {
    return const AppTile(
      radius: 18,
      padding: EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SpacingScale.s8,
        children: [
          FractionallySizedBox(widthFactor: 0.5, child: ClayBar(height: 30)),
          FractionallySizedBox(widthFactor: 0.7, child: ClayBar(height: 10)),
        ],
      ),
    );
  }
}
