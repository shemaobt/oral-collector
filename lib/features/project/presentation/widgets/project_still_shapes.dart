import 'package:flutter/widgets.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/clay_bar.dart';

class ProjectStillHead extends StatelessWidget {
  const ProjectStillHead({super.key});

  @override
  Widget build(BuildContext context) {
    return _loading(
      context,
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            ClayBar(width: 190, height: 26),
            ClayBar(width: 110),
            ClayBar(),
          ],
        ),
      ),
    );
  }
}

class ProjectStillNumbers extends StatelessWidget {
  const ProjectStillNumbers({super.key, this.wide = false});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    return _loading(
      context,
      Row(
        spacing: wide ? 12 : 10,
        children: [
          const Expanded(flex: 100, child: ProjectStillNumber()),
          Expanded(flex: wide ? 130 : 145, child: const ProjectStillNumber()),
          const Expanded(flex: 100, child: ProjectStillNumber()),
        ],
      ),
    );
  }
}

class ProjectStillNumber extends StatelessWidget {
  const ProjectStillNumber({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppTile(
      radius: 18,
      padding: EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [ClayBar(width: 44, height: 34), ClayBar(height: 12)],
      ),
    );
  }
}

Widget _loading(BuildContext context, Widget shapes) => Semantics(
  container: true,
  image: true,
  label: AppLocalizations.of(context).common_loading,
  excludeSemantics: true,
  child: shapes,
);
