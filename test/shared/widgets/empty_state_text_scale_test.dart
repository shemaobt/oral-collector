// ENG-178: shared EmptyState must survive large system fonts (MediaQuery
// textScaler) without overflowing. Rendered on a realistic phone viewport so a
// long description at large scale actually has to fit the screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/empty_state.dart';

import '../../support/text_scale.dart';

const _title = 'No recordings in this project yet';
const _description =
    'Once you record or import audio it will appear here. Recordings you '
    'capture on this device are stored locally and uploaded to the project '
    'archive when a connection is available. Pull to refresh if you expect to '
    'see items that have not appeared yet.';

Future<void> _pump(WidgetTester tester, double scale) async {
  await pumpAtTextScale(
    tester,
    scale: scale,
    child: EmptyState(
      icon: LucideIcons.listMusic,
      title: _title,
      description: _description,
      action: FilledButton(onPressed: () {}, child: const Text('Add')),
    ),
  );
  await tester.pump();
}

void main() {
  for (final width in const [390.0, 1200.0]) {
    testWidgets('the block is centred on a ${width.toInt()} dp screen even '
        'under loose width', (tester) async {
      await pumpAtTextScale(
        tester,
        size: Size(width, 844),
        child: Stack(
          children: [
            EmptyState.sign(
              sign: Sign.mic,
              title: 'Short',
              action: FilledButton(onPressed: () {}, child: const Text('Go')),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(tester.getCenter(find.byType(AppDisc)).dx, closeTo(width / 2, 1));
      expect(tester.getCenter(find.text('Go')).dx, closeTo(width / 2, 1));
    });
  }

  testWidgets('textGap sets the space between title, sentence and button', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      child: EmptyState.sign(
        sign: Sign.mic,
        title: 'Title',
        description: 'Sentence',
        textGap: 6,
        action: FilledButton(onPressed: () {}, child: const Text('Go')),
      ),
    );
    await tester.pump();

    final titleBottom = tester.getBottomLeft(find.text('Title')).dy;
    final sentence = tester.getRect(find.text('Sentence'));
    expect(sentence.top - titleBottom, closeTo(6, 0.5));
  });

  for (final scale in const [1.0, 1.3, 2.0]) {
    testWidgets('does not overflow at ${scale}x', (tester) async {
      await _pump(tester, scale);
      expectNoOverflow(tester);
    });
  }

  testWidgets('title and description stay in the tree at 2.0x', (tester) async {
    await _pump(tester, 2.0);
    expect(find.text(_title), findsOneWidget);
    expect(find.text(_description), findsOneWidget);
  });
}
