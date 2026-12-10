import 'package:flutter/widgets.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/clay_bar.dart';
import '../../../../shared/widgets/still_rows.dart';

const double _titleBar = 20;
const List<double> _cardBars = [0.42, 1, 1, 0.7];

class HomeStillCard extends StatelessWidget {
  const HomeStillCard({super.key, required this.padding});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Semantics(
        image: true,
        label: AppLocalizations.of(context).common_loading,
        excludeSemantics: true,
        child: AppTile(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < _cardBars.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                FractionallySizedBox(
                  widthFactor: _cardBars[i],
                  child: ClayBar(height: i == 0 ? _titleBar : 14),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class HomeStillList extends StatelessWidget {
  const HomeStillList({super.key, required this.padding});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FractionallySizedBox(
            widthFactor: 0.32,
            child: ClayBar(height: _titleBar),
          ),
          SizedBox(height: 12),
          AppTile(padding: EdgeInsets.all(18), child: StillRows()),
        ],
      ),
    );
  }
}
