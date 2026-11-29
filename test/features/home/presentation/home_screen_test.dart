import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/genre_detail_screen.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/widgets/falta_fazer.dart';
import 'package:oral_collector/features/home/presentation/widgets/internet_line.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/shared/widgets/quiet_line.dart';
import 'package:oral_collector/shared/widgets/status_banner.dart';

import '../../../support/router_app.dart';

class _Home extends HomeNotifier {
  _Home([this._home = const HomeState()]);

  final HomeState _home;

  @override
  HomeState build() => _home;

  @override
  Future<void> refreshAll() async {}

  @override
  void computeTotals() {}
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => GenreState(
    genres: [for (final (id, name) in _genreNames) Genre(id: id, name: name)],
  );

  @override
  Future<void> fetchGenres() async {}
}

class _ServerHours extends StatsNotifier {
  @override
  StatsState build() => StatsState(
    genreStats: {
      for (final (id, seconds) in _serverHours)
        id: GenreStat(
          genreId: id,
          totalDurationSeconds: seconds,
          recordingCount: 1,
        ),
    },
  );

  @override
  Future<void> fetchGenreStats(String projectId) async {}
}

const _genreNames = [
  ('n', 'Narrative'),
  ('p', 'Poetic / Song'),
  ('i', 'Instructional / Regulatory'),
  ('d', 'Oral Discourse'),
];
const _serverHours = [
  ('n', 18600.0),
  ('p', 7200.0),
  ('i', 11400.0),
  ('d', 3000.0),
];

class _SyncAt extends SyncNotifier {
  _SyncAt(this._state);

  final SyncState _state;

  @override
  SyncState build() => _state;

  @override
  Future<void> processQueue() async {}
}

class _Network implements ConnectivityService {
  _Network({required this.wifi});

  final bool? wifi;

  @override
  Future<bool> get isOnline async => true;

  @override
  Future<bool> get isOnWifi => switch (wifi) {
    final onWifi? => Future.value(onWifi),
    null => Completer<bool>().future,
  };

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

const _offline = 'No internet. What you record stays here.';
const _waitingWifi = '3 waiting for Wi-Fi';
const _heldForWifi = SyncState(
  isOnline: true,
  pendingUploadCount: 3,
  blockReason: SyncBlockReason.wifiOnly,
);

void main() {
  group('internet line', () {
    for (final (name, sync, wifi, saying) in [
      ('offline, nothing waiting', const SyncState(), false, _offline),
      (
        'offline, 3 waiting',
        const SyncState(pendingUploadCount: 3),
        false,
        '3 waiting for internet',
      ),
      (
        'online off Wi-Fi, 3 waiting for Wi-Fi only',
        const SyncState(isOnline: true, pendingUploadCount: 3),
        false,
        _waitingWifi,
      ),
      ('held for Wi-Fi, Wi-Fi unknown', _heldForWifi, null, _waitingWifi),
      ('held for Wi-Fi, now on Wi-Fi', _heldForWifi, true, null),
      (
        'online on Wi-Fi, 3 waiting',
        const SyncState(isOnline: true, pendingUploadCount: 3),
        true,
        null,
      ),
      ('online, nothing waiting', const SyncState(isOnline: true), false, null),
    ]) {
      testWidgets('$name: ${saying ?? 'no line'}', (tester) async {
        await pumpApp(
          tester,
          at: '/home',
          overrides: [
            homeNotifierProvider.overrideWith(_Home.new),
            syncNotifierProvider.overrideWith(() => _SyncAt(sync)),
            connectivityServiceProvider.overrideWithValue(_Network(wifi: wifi)),
          ],
        );

        final line = find.descendant(
          of: find.byType(InternetLine),
          matching: find.byType(Text),
        );
        expect(
          saying == null ? line : find.text(saying),
          saying == null ? findsNothing : findsOneWidget,
        );
        expect(find.byType(StatusBanner), findsNothing);
      });
    }

    testWidgets('under «Falta fazer», 2 px below it', (tester) async {
      await pumpApp(
        tester,
        at: '/home',
        overrides: [
          homeNotifierProvider.overrideWith(
            () => _Home(const HomeState(incompleteCount: 1)),
          ),
          syncNotifierProvider.overrideWith(() => _SyncAt(const SyncState())),
          connectivityServiceProvider.overrideWithValue(_Network(wifi: false)),
        ],
      );

      expect(find.text(_offline), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(QuietLine)).dy -
            tester.getBottomLeft(find.byType(FaltaFazer)).dy,
        2,
      );
    });
  });

  testWidgets('«Gêneros» totals Home\'s hours, rows show the server\'s, and '
      'a row opens nothing', (tester) async {
    await pumpApp(
      tester,
      at: '/home',
      overrides: [
        homeNotifierProvider.overrideWith(
          () => _Home(const HomeState(totalDuration: 41400)),
        ),
        genreNotifierProvider.overrideWith(_Genres.new),
        statsNotifierProvider.overrideWith(_ServerHours.new),
        connectivityServiceProvider.overrideWithValue(_Network(wifi: true)),
      ],
    );
    await tester.scrollUntilVisible(find.text('50 min'), 200);

    expect(find.text('11 h 30 min'), findsOneWidget);
    for (final hours in ['5 h 10 min', '2 h', '3 h 10 min', '50 min']) {
      expect(find.text(hours), findsOneWidget);
    }
    await tester.tap(find.text('2 h'));
    await tester.pumpAndSettle();
    expect(find.byType(GenreDetailScreen), findsNothing);
    expect(
      Navigator.of(tester.element(find.byType(Scaffold).first)).canPop(),
      isFalse,
    );
  });
}
