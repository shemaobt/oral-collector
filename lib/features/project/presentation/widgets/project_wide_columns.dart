import 'package:flutter/widgets.dart';

import '../../../../shared/widgets/wide_page_sides.dart';
import '../../../storyteller/presentation/widgets/storytellers_section.dart';
import 'hours_section.dart';

const double _columnGap = 28;
const double _hoursWidth = 360;
const double _partGap = 22;
EdgeInsetsDirectional projectWidePadding(double start, double end) =>
    EdgeInsetsDirectional.fromSTEB(start, 20, end, 40);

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
    return WidePageSides(
      builder: (context, start, end) => ListView(
        padding: projectWidePadding(start, end),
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
      ),
    );
  }
}
