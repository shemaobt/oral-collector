import 'package:flutter/widgets.dart';

import '../../../storyteller/presentation/widgets/storytellers_section.dart';
import 'hours_section.dart';

const double _columnGap = 28;
const double _hoursWidth = 360;
const double _partGap = 22;
const projectWidePadding = EdgeInsetsDirectional.fromSTEB(28, 20, 12, 40);

class ProjectWideColumns extends StatelessWidget {
  const ProjectWideColumns({
    super.key,
    required this.projectId,
    required this.parts,
  });

  final String projectId;
  final List<Widget> parts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: projectWidePadding,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _columnGap,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...parts,
                  const SizedBox(height: _partGap),
                  StorytellersSection(projectId: projectId),
                ],
              ),
            ),
            SizedBox(
              width: _hoursWidth,
              child: HoursSection(projectId: projectId),
            ),
          ],
        ),
      ],
    );
  }
}
