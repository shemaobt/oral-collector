import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/needs_you_block.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_row.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/hand_cut_disc.dart';
import 'package:oral_collector/shared/widgets/needs_you_block.dart';

import '../../../../support/text_scale.dart';

final _l10n = AppLocalizationsEn();

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();
}

class _Idle extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
}

Future<void> _pump(
  WidgetTester tester,
  ThemeData theme, {
  Size size = kPhoneSize,
  double scale = 1,
}) => pumpAtTextScale(
  tester,
  theme: theme,
  size: size,
  scale: scale,
  overrides: [
    genreNotifierProvider.overrideWith(_Genres.new),
    syncNotifierProvider.overrideWith(_Idle.new),
    storytellerNamesProvider.overrideWith((_) async => const {}),
  ],
  child: SingleChildScrollView(
    child: RecordingsNeedsYouBlock(
      recordings: [
        LocalRecordingEntity(
          id: 'r1',
          projectId: 'p1',
          genreId: 'g1',
          title: 'River story',
          durationSeconds: 30,
          fileSizeBytes: 1024,
          format: 'm4a',
          cleaningStatus: 'none',
          retryCount: 0,
          uploadedBytes: 0,
          localFilePath: '/nowhere/r1.m4a',
          uploadStatus: 'failed_conflict',
          recordedAt: DateTime(2026, 1, 1),
          createdAt: DateTime(2026, 1, 1),
        ),
      ],
      canEdit: (_) => true,
      onOpen: (_) {},
      onAction: (_, _) {},
    ),
  ),
);

Color? _ink(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return max(x, y) / min(x, y);
}

void main() {
  for (final (mode, theme, name, reason) in [
    (
      'light',
      AppTheme.lightTheme,
      AppColors.light.foreground,
      AppColors.light.secondary,
    ),
    ('dark', AppTheme.darkTheme, AppColors.dark.noteInk, AppColors.secondary),
  ]) {
    testWidgets('in $mode the name is ink and the reason is muted', (
      tester,
    ) async {
      await _pump(tester, theme);

      expect(_ink(tester, 'River story'), name);
      expect(_ink(tester, _l10n.recording_needNameTaken), reason);
    });
  }

  testWidgets('in dark the sign reads on the pale square of its row', (
    tester,
  ) async {
    await _pump(tester, AppTheme.darkTheme);

    final square = tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(AppDisc),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    final fill = (square.painter! as HandCutDiscPainter).fill;
    final brush = find.descendant(
      of: find.byType(AppDisc),
      matching: find.byType(BrushSign),
    );
    final sign =
        tester.widget<BrushSign>(brush).color ??
        IconTheme.of(tester.element(brush)).color!;
    expect(fill, AppColors.notePale);
    expect(_contrast(sign, fill), greaterThanOrEqualTo(4.0));
  });

  testWidgets('an entry with a one-line reason sits where cv01 draws it', (
    tester,
  ) async {
    await _pump(tester, AppTheme.lightTheme, size: const Size(1000, 800));

    final block = tester.getRect(find.byType(NeedsYouBlock));
    final square = tester.getRect(find.byType(AppDisc));
    final button = tester.getRect(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(Material),
      ),
    );
    expect(square.top - block.top, closeTo(53, 3));
    expect(button.top - square.bottom, closeTo(14, 3));
  });

  for (final (width, top, gap) in [(390.0, 60, 22), (360.0, 69, 31)]) {
    testWidgets('at $width dp a wrapped reason centres the disc on its row', (
      tester,
    ) async {
      await _pump(tester, AppTheme.lightTheme, size: Size(width, 640));

      final block = tester.getRect(find.byType(NeedsYouBlock));
      final row = tester.getRect(find.byType(AppRow));
      final square = tester.getRect(find.byType(AppDisc));
      final button = tester.getRect(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      expect(square.center.dy, closeTo(row.center.dy, 1));
      expect(square.top - block.top, closeTo(top, 3));
      expect(button.top - square.bottom, closeTo(gap, 3));
    });
  }

  int linesOf(WidgetTester tester) {
    final line = tester.renderObject<RenderParagraph>(
      find.text(_l10n.recording_needNameTaken),
    );
    final one = line.getFullHeightForCaret(const TextPosition(offset: 0));
    return (line.size.height / one).round();
  }

  testWidgets('a reason that fits one line stays on one line', (tester) async {
    await _pump(tester, AppTheme.lightTheme, size: const Size(1000, 800));

    expect(linesOf(tester), 1);
  });

  testWidgets('a reason that does not fit goes on whole, never cut', (
    tester,
  ) async {
    await _pump(
      tester,
      AppTheme.lightTheme,
      size: const Size(360, 640),
      scale: 2,
    );

    expect(linesOf(tester), greaterThan(1));
    expect(
      tester
          .renderObject<RenderParagraph>(
            find.text(_l10n.recording_needNameTaken),
          )
          .didExceedMaxLines,
      isFalse,
    );
  });
}
