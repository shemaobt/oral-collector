import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

final _asked = <String>[];

class _Genres extends GenreNotifier {
  _Genres(this._held);

  final List<Genre> _held;

  @override
  GenreState build() => GenreState(genres: _held);

  @override
  Future<void> fetchGenres() async {}
}

class _Stats extends StatsNotifier {
  _Stats(this._held);

  final StatsState _held;
  @override
  StatsState build() => _held;

  @override
  Future<void> fetchGenreStats(String projectId) async => _asked.add(projectId);
}

class _Sync extends SyncNotifier {
  _Sync(this._online);

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online, connectivityKnown: true);

  void comeBack() => state = state.copyWith(isOnline: true);
}

const _held = StatsState(genreStats: _answer, answeredFor: 'p1');

Future<_Sync> _pump(
  WidgetTester tester, {
  bool nothingHeld = false,
  bool online = true,
}) async {
  _asked.clear();
  final stats = _Stats(nothingHeld ? const StatsState() : _held);
  final sync = _Sync(online);
  await pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    overrides: [
      genreNotifierProvider.overrideWith(
        () => _Genres(nothingHeld ? const [] : _genres),
      ),
      statsNotifierProvider.overrideWith(() => stats),
      syncNotifierProvider.overrideWith(() => sync),
    ],
    child: const ProjectHoursScreen(projectId: 'p1'),
  );
  await tester.pump();
  return sync;
}

void main() {
  testWidgets('the genres show under the title and its line', (tester) async {
    await _pump(tester);

    expect(find.text(_l10n.projectHours_title), findsOneWidget);
    expect(find.text(_l10n.projectHours_lead), findsOneWidget);
    expect(find.text(_l10n.genre_narrative), findsOneWidget);
    expect(find.text('18 gravações'), findsOneWidget);
  });

  testWidgets('the unclassified bucket has no section', (tester) async {
    await _pump(tester);

    expect(find.text(_l10n.recording_unclassified), findsNothing);
    expect(find.text(_l10n.recording_unclassifiedDesc), findsNothing);
  });

  testWidgets('the screen asks the server for the hours on open', (
    tester,
  ) async {
    await _pump(tester);

    expect(_asked, ['p1']);
  });

  testWidgets('nothing held shows two sections of still rows', (tester) async {
    await _pump(tester, nothingHeld: true);

    expect(find.byType(StillRows), findsNWidgets(2));
  });

  testWidgets('no internet and nothing held says so until it returns', (
    tester,
  ) async {
    final sync = await _pump(tester, nothingHeld: true, online: false);

    expect(find.text(_l10n.projectSettings_noInternet), findsOneWidget);
    expect(find.text(_l10n.projectHours_noInternetDescription), findsOne);
    expect(_asked, isEmpty);

    sync.comeBack();
    await tester.pump();

    expect(_asked, ['p1']);
  });

  testWidgets('Tentar de novo asks the server again', (tester) async {
    await _pump(tester, nothingHeld: true, online: false);

    await tester.tap(find.text(_l10n.common_retry));

    expect(_asked, ['p1']);
  });
}
