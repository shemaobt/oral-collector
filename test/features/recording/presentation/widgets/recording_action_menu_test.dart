import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_action_menu.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';

const _testColors = AppColorSet(
  primary: Color(0xFF000000),
  accent: Color(0xFFBE4A01),
  background: Color(0xFFFFFFFF),
  foreground: Color(0xFF222222),
  card: Color(0xFFEEEEEE),
  surfaceAlt: Color(0xFFDDDDDD),
  secondary: Color(0xFF333333),
  info: Color(0xFF444444),
  onPrimary: Color(0xFFFFFFFF),
  border: Color(0xFFCCCCCC),
  error: Color(0xFFAA0000),
  deep: Color(0xFF000000),
  soft: Color(0xFF000000),
  wood: Color(0xFF000000),
  pale: Color(0xFF000000),
  tint: Color(0xFF000000),
  mic: Color(0xFF000000),
  clay: Color(0xFF000000),
  sand: Color(0xFF000000),
  onColor: Color(0xFF000000),
  knob: Color(0xFF000000),
  count: Color(0xFF000000),
  onSoft: Color(0xFF000000),
  noteInk: Color(0xFF000000),
  stretch: Color(0xFF000000),
  photoShade: Color(0xFF000000),
  glassLine: Color(0xFFFFFFFF),
);

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: Scaffold(body: child),
);

RecordingActionMenu _menu({
  required bool isUnclassified,
  required void Function(String) onPick,
}) => RecordingActionMenu(
  colors: _testColors,
  isUnclassified: isUnclassified,
  isFlaggedForCleaning: false,
  onToggleCleaning: () => onPick('cleaning'),
  onTrim: () => onPick('trim'),
  onExport: () => onPick('export'),
  onReplace: () => onPick('replace'),
  onMove: () => onPick('move'),
  onClassify: () => onPick('classify'),
  onDelete: () => onPick('delete'),
);

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('shows nothing until the icon is tapped', (tester) async {
    await tester.pumpWidget(
      _wrap(_menu(isUnclassified: false, onPick: (_) {})),
    );

    expect(find.text(l10n.recording_splitRecording), findsNothing);

    await tester.tap(find.byType(RoundButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.recording_splitRecording), findsOneWidget);
  });

  testWidgets('shows the move item when classified', (tester) async {
    await tester.pumpWidget(
      _wrap(_menu(isUnclassified: false, onPick: (_) {})),
    );
    await tester.tap(find.byType(RoundButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.recording_moveCategory), findsOneWidget);
    expect(find.text(l10n.classify_action), findsNothing);
  });

  testWidgets('shows the classify item when unclassified', (tester) async {
    await tester.pumpWidget(_wrap(_menu(isUnclassified: true, onPick: (_) {})));
    await tester.tap(find.byType(RoundButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.classify_action), findsOneWidget);
    expect(find.text(l10n.recording_moveCategory), findsNothing);
  });

  testWidgets('selecting an item fires its callback', (tester) async {
    String? picked;
    await tester.pumpWidget(
      _wrap(_menu(isUnclassified: false, onPick: (v) => picked = v)),
    );
    await tester.tap(find.byType(RoundButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.recording_splitRecording));
    await tester.pumpAndSettle();

    expect(picked, 'trim');
  });

  testWidgets('the disc is announced only as «More actions»', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(_menu(isUnclassified: false, onPick: (_) {})),
    );

    final node = tester.getSemantics(find.byType(PopupMenuButton<String>));

    expect(node.label, isNot(contains('Show menu')));
    expect(node.tooltip, isEmpty);
    expect(find.bySemanticsLabel(l10n.common_moreActions), findsOneWidget);
    handle.dispose();
  });
}
