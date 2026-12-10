import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/project/presentation/project_hours_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';

import '../../../support/text_scale.dart';

final _l10n = AppLocalizationsPt();

const _genres = [
  Genre(
    id: 'g1',
    name: 'Narrative',
    icon: 'book-open',
    subcategories: [
      Subcategory(id: 's1', genreId: 'g1', name: 'Origin / Creation Story'),
    ],
  ),
  Genre(id: 'g2', name: 'Poetic / Song'),
  Genre(
    id: 'unclassified',
    name: 'Unclassified',
    subcategories: [
      Subcategory(id: 'unclassified', genreId: 'unclassified', name: 'Other'),
    ],
  ),
];

const _answer = {
  'g1': GenreStat(
    genreId: 'g1',
    totalDurationSeconds: 7500,
    recordingCount: 18,
    subcategories: {
      's1': SubcategoryStat(
        subcategoryId: 's1',
        totalDurationSeconds: 7500,
        recordingCount: 18,
      ),
    },
  ),
};

var _genresHeld = true;
String? _statsHeldFor;
var _serverAnswers = true;
var _online = true;
Completer<void>? _gate;

class _Genres extends GenreNotifier {
  @override
  GenreState build() =>
      GenreState(genres: _genresHeld ? _genres : const <Genre>[]);

  @override
  Future<void> fetchGenres() async {
    await _gate?.future;
    if (_serverAnswers) state = const GenreState(genres: _genres);
  }
}

class _Stats extends StatsNotifier {
  @override
  StatsState build() => StatsState(
    genreStats: _statsHeldFor == null ? const {} : _answer,
    answeredFor: _statsHeldFor,
  );

  @override
  Future<void> fetchGenreStats(String projectId) async {
    await _gate?.future;
    if (_serverAnswers) {
      state = const StatsState(genreStats: _answer, answeredFor: 'p1');
    }
  }
}

class _Sync extends SyncNotifier {
  @override
  SyncState build() => SyncState(isOnline: _online, connectivityKnown: true);

  void comeBack() => state = state.copyWith(isOnline: true);
}

Future<void> _pump(
  WidgetTester tester, {
  bool genresHeld = true,
  String? statsHeldFor,
  bool serverAnswers = true,
  bool online = true,
  bool slow = false,
  Size size = kPhoneSize,
  double scale = 1.0,
  ThemeData? theme,
}) async {
  _genresHeld = genresHeld;
  _statsHeldFor = statsHeldFor;
  _serverAnswers = serverAnswers;
  _online = online;
  _gate = slow ? Completer<void>() : null;
  await pumpAtTextScale(
    tester,
    size: size,
    scale: scale,
    theme: theme,
    locale: const Locale('pt'),
    overrides: [
      genreNotifierProvider.overrideWith(_Genres.new),
      statsNotifierProvider.overrideWith(_Stats.new),
      syncNotifierProvider.overrideWith(_Sync.new),
    ],
    child: const ProjectHoursScreen(projectId: 'p1'),
  );
  await tester.pump();
}

void _comeBack(WidgetTester tester) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(ProjectHoursScreen)),
  );
  (container.read(syncNotifierProvider.notifier) as _Sync).comeBack();
}

void _expectHours() {
  expect(find.text('18 gravações'), findsOneWidget);
  expect(find.text('2 h 5 min'), findsNWidgets(2));
}

void main() {
  testWidgets('the hours show once the server answers on open', (tester) async {
    await _pump(tester);

    _expectHours();
  });

  testWidgets('a genre is named by its short name', (tester) async {
    await _pump(tester, size: const Size(1200, 844));

    expect(find.text('Poético'), findsOneWidget);
  });

  testWidgets('nothing held shows still rows until the server answers', (
    tester,
  ) async {
    await _pump(tester, genresHeld: false, slow: true);

    expect(find.byType(StillRows), findsNWidgets(2));

    _gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    _expectHours();
  });

  testWidgets('hours held show at once, even without internet', (tester) async {
    await _pump(tester, statsHeldFor: 'p1', online: false);

    _expectHours();
    expect(find.text(_l10n.projectSettings_noInternet), findsNothing);
  });

  testWidgets('hours of another project never read as nothing recorded', (
    tester,
  ) async {
    await _pump(tester, statsHeldFor: 'p2', slow: true);

    expect(find.byType(StillRows), findsNWidgets(2));
    expect(find.text(_l10n.projectHours_none), findsNothing);
    expect(find.text('0 min'), findsNothing);
  });

  testWidgets('no internet and nothing held says so, and loads on return', (
    tester,
  ) async {
    await _pump(tester, genresHeld: false, online: false);

    expect(find.text(_l10n.projectSettings_noInternet), findsOneWidget);
    expect(find.text(_l10n.projectHours_noInternetDescription), findsOne);

    _comeBack(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    _expectHours();
  });

  testWidgets('Tentar de novo loads the hours', (tester) async {
    await _pump(tester, genresHeld: false, online: false);

    await tester.tap(find.text(_l10n.common_retry));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    _expectHours();
  });

  testWidgets('a server error with nothing held offers to try again', (
    tester,
  ) async {
    await _pump(tester, genresHeld: false, serverAnswers: false);

    expect(find.text(_l10n.projectHours_loadFailed), findsOneWidget);
    expect(find.byType(StillRows), findsNothing);

    _serverAnswers = true;
    await tester.tap(find.text(_l10n.common_retry));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    _expectHours();
  });

  group('the title of the screen', () {
    setUpAll(() async {
      final loader = FontLoader('CaveatBrush')
        ..addFont(rootBundle.load('assets/fonts/CaveatBrush-Regular.ttf'));
      await loader.load();
    });

    Future<void> pumpAt(WidgetTester tester, Size size, double scale) => _pump(
      tester,
      statsHeldFor: 'p1',
      size: size,
      scale: scale,
      theme: AppTheme.lightTheme,
    );

    bool cut(WidgetTester tester) => tester
        .renderObject<RenderParagraph>(find.text(_l10n.projectHours_title))
        .didExceedMaxLines;

    for (final (width, scale) in const [
      (360.0, 1.0),
      (360.0, 1.3),
      (390.0, 1.0),
    ]) {
      testWidgets('shows whole at $width dp and ${scale}x', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpAt(tester, Size(width, 844), scale);

        expect(cut(tester), isFalse);
        expect(
          tester.getRect(find.text(_l10n.projectHours_title)).bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom + 0.5),
        );
      });
    }

    testWidgets('stays on one line on a wide window', (tester) async {
      await pumpAt(tester, const Size(1200, 844), 1.0);

      expect(cut(tester), isFalse);
      expect(
        tester.getSize(find.text(_l10n.projectHours_title)).height,
        lessThan(48),
      );
    });
  });
}
