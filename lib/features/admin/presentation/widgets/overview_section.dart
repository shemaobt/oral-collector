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
const _widePadding = EdgeInsetsDirectional.fromSTEB(18, 18, 18, 16);

class OverviewSection extends StatelessWidget {
  const OverviewSection({
    super.key,
    this.stats,
    this.unknown = false,
    this.wide = false,
  });

  final AdminStats? stats;
  final bool unknown;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final held = stats;
    if (held == null && !unknown) {
      return wide ? const _StillRow() : const _StillNumbers();
    }
    final seconds = held?.totalDurationSeconds;
    final hours = StatTile(
      value: seconds == null ? _dash : formatHoursMinutes(seconds),
      label: l10n.admin_totalHours,
      padding: wide ? _widePadding : null,
      semanticLabel: seconds == null
          ? null
          : '${spokenHoursMinutes(l10n, seconds)} ${l10n.admin_totalHours}',
    );
    if (wide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            Expanded(
              child: _count(held?.totalProjects, l10n.admin_totalProjects),
            ),
            Expanded(child: _count(held?.totalLanguages, l10n.admin_languages)),
            Expanded(
              child: _count(held?.totalRecordings, l10n.admin_recordings),
            ),
            Expanded(child: hours),
            Expanded(child: _count(held?.activeUsers, l10n.admin_activeUsers)),
          ],
        ),
      );
    }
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
        hours,
      ],
    );
  }

  Widget _count(int? count, String label) => StatTile(
    value: '${count ?? _dash}',
    label: label,
    padding: wide ? _widePadding : null,
  );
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

class _StillRow extends StatelessWidget {
  const _StillRow();

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: AppLocalizations.of(context).common_loading,
    excludeSemantics: true,
    child: Row(
      spacing: _gap,
      children: [
        for (var i = 0; i < 5; i++)
          const Expanded(child: _StillNumber(_widePadding)),
      ],
    ),
  );
}

class _StillNumber extends StatelessWidget {
  const _StillNumber([this.padding = const EdgeInsets.all(14)]);

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      radius: 18,
      padding: padding,
      child: const Column(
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
