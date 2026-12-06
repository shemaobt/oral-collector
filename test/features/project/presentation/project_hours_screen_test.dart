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

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(genres: _genres);

  @override
  Future<void> fetchGenres() async {}
}

class _Stats extends StatsNotifier {
  final asked = <String>[];

  @override
  StatsState build() =>
      const StatsState(genreStats: _answer, answeredFor: 'p1');

  @override
  Future<void> fetchGenreStats(String projectId) async => asked.add(projectId);
}

class _Online extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true, connectivityKnown: true);
}

Future<_Stats> _pump(WidgetTester tester) async {
  final stats = _Stats();
  await pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    overrides: [
      genreNotifierProvider.overrideWith(_Genres.new),
      statsNotifierProvider.overrideWith(() => stats),
      syncNotifierProvider.overrideWith(_Online.new),
    ],
    child: const ProjectHoursScreen(projectId: 'p1'),
  );
  await tester.pump();
  return stats;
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
    final stats = await _pump(tester);

    expect(stats.asked, ['p1']);
  });
}
