import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/features/project/presentation/widgets/project_doors.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

import '../../../../support/text_scale.dart';

final _l10n = AppLocalizationsPt();

void main() {
  testWidgets('the hours door opens the hours, under the storytellers', (
    tester,
  ) async {
    var opened = 0;
    await pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      child: ProjectDoors(
        storytellerCount: 4,
        onStorytellers: () {},
        onHours: () => opened++,
      ),
    );

    final hours = find.text(_l10n.projectHours_title);
    expect(
      tester.getTopLeft(hours).dy,
      greaterThan(tester.getTopLeft(find.text(_l10n.storyteller_title)).dy),
    );
    expect(
      tester
          .getSize(
            find.ancestor(of: hours, matching: find.byType(Padding)).first,
          )
          .height,
      greaterThanOrEqualTo(58),
    );
    expect(find.text('4'), findsOneWidget);

    await tester.tap(hours);

    expect(opened, 1);
  });
}
