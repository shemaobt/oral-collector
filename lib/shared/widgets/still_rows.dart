import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import 'clay_bar.dart';

const double _rowGap = 18;
const double _shape = 44;
const double _shapeGap = 14;
const double _barGap = 8;
const double _firstBar = 14;
const double _secondBar = 10;

const List<(double, double)> _rows = [(0.62, 0.40), (0.48, 0.36), (0.70, 0.44)];

class StillRows extends StatelessWidget {
  const StillRows({super.key, this.count = 3, this.label});

  final int count;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: label ?? AppLocalizations.of(context).common_loading,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < count.clamp(1, _rows.length); i++) ...[
            if (i > 0) const SizedBox(height: _rowGap),
            _StillRow(first: _rows[i].$1, second: _rows[i].$2),
          ],
        ],
      ),
    );
  }
}

class _StillRow extends StatelessWidget {
  const _StillRow({required this.first, required this.second});

  final double first;
  final double second;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ClayBar(width: _shape, height: _shape),
        const SizedBox(width: _shapeGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                widthFactor: first,
                child: const ClayBar(height: _firstBar),
              ),
              const SizedBox(height: _barGap),
              FractionallySizedBox(
                widthFactor: second,
                child: const ClayBar(height: _secondBar),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
