import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/home/presentation/home_screen.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/home/presentation/widgets/latest_recordings.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_notifier.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_state.dart';
import 'package:oral_collector/features/project/presentation/create_project_dialog.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/shared/widgets/app_shell/floating_nav_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/router_app.dart';

class _Home extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}

  @override
  void computeTotals() {}
}

class _Sync extends OnlineSync {
  @override
  Future<int> getLocalStorageUsed() async => 0;

  @override
  Future<({int usedBytes, int freeBytes, int totalBytes})>
  getStorageSnapshot() async => (usedBytes: 0, freeBytes: 0, totalBytes: 0);
}

class _NoInvites extends InviteNotifier {
  @override
  InviteState build() => const InviteState();

  @override
  Future<void> fetchInvites() async {}
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => GenreState(
    genres: [for (final id in 'abcd'.split('')) Genre(id: id, name: id)],
  );

  @override
  Future<void> fetchGenres() async {}
}

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() => const ProjectStorytellersState();

  @override
  Future<void> fetch(String projectId) async {}
}

final _latest = [
  for (var i = 0; i < 3; i++)
    (
      recording: LocalRecordingEntity(
        id: 'rv$i',
        projectId: 'p1',
        genreId: 'a',
        title: 'rv$i',
        durationSeconds: 60,
        fileSizeBytes: 1,
        format: 'm4a',
        localFilePath: '',
        uploadStatus: 'uploaded',
        cleaningStatus: 'none',
        recordedAt: DateTime(2026),
        createdAt: DateTime(2026),
        retryCount: 0,
        uploadedBytes: 1,
      ),
      storytellerName: null,
    ),
];

void main() {
  for (final (path, scale, last) in [
    ('/home', 2.0, find.byType(LatestRecordings)),
    ('/profile', 1.0, find.text('Delete Account')),
  ]) {
    testWidgets(
      'three buttons: the end of $path at ${scale}x clears the pill and disc',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        tester.view.viewPadding = const FakeViewPadding(bottom: 144);
        tester.view.padding = const FakeViewPadding(bottom: 144);
        tester.view.systemGestureInsets = FakeViewPadding.zero;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await pumpApp(
          tester,
          at: path,
          overrides: [
            homeNotifierProvider.overrideWith(_Home.new),
            syncNotifierProvider.overrideWith(_Sync.new),
            inviteNotifierProvider.overrideWith(_NoInvites.new),
            genreNotifierProvider.overrideWith(_Genres.new),
            latestRecordingsProvider.overrideWithValue(AsyncData(_latest)),
          ],
        );
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -4000));
        await tester.pumpAndSettle();

        final discTop = tester
            .getTopLeft(find.bySemanticsLabel('Record tab'))
            .dy;
        final pillTop =
            tester.getTopLeft(find.byType(FloatingNavBar)).dy +
            FloatingNavBar.discOverhang;
        expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(discTop));
        expect(discTop, lessThan(pillTop));
      },
    );
  }

  testWidgets(
    'three buttons: the create-project sheet ends above the pill and disc',
    variant: TargetPlatformVariant.only(TargetPlatform.android),
    (tester) async {
      tester.view.viewPadding = const FakeViewPadding(bottom: 144);
      tester.view.padding = const FakeViewPadding(bottom: 144);
      tester.view.systemGestureInsets = FakeViewPadding.zero;
      addTearDown(tester.view.reset);
      await pumpApp(
        tester,
        at: '/home',
        overrides: [
          homeNotifierProvider.overrideWith(_Home.new),
          syncNotifierProvider.overrideWith(_Sync.new),
          inviteNotifierProvider.overrideWith(_NoInvites.new),
          genreNotifierProvider.overrideWith(_Genres.new),
          latestRecordingsProvider.overrideWithValue(AsyncData(_latest)),
        ],
      );

      unawaited(
        showCreateProjectSheet(tester.element(find.byType(HomeScreen))),
      );
      await tester.pumpAndSettle();

      final discTop = tester.getTopLeft(find.bySemanticsLabel('Record tab')).dy;
      final button = find.widgetWithText(ElevatedButton, 'Create project');
      expect(tester.getBottomLeft(button).dy, lessThanOrEqualTo(discTop));
    },
  );

  for (final (mode, inset) in [('gesture', 24.0), ('three buttons', 144.0)]) {
    testWidgets(
      '$mode: the confirmation step ends just above the disc, not a band over it',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.viewPadding = FakeViewPadding(bottom: inset);
        tester.view.padding = FakeViewPadding(bottom: inset);
        tester.view.systemGestureInsets = FakeViewPadding.zero;
        addTearDown(tester.view.reset);
        await pumpApp(
          tester,
          at: '/recovery-confirm',
          overrides: [
            projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
            pendingRecoveryProvider.overrideWith(
              (ref) => const PendingRecovery(
                result: RecordingResult(
                  filePath: '/none/confirmation_end.m4a',
                  durationSeconds: 5,
                  format: 'm4a',
                ),
                sessionId: 's1',
                genreId: 'g1',
                subcategoryId: null,
              ),
            ),
          ],
        );
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -4000));
        await tester.pumpAndSettle();

        final discTop = tester
            .getTopLeft(find.bySemanticsLabel('Record tab'))
            .dy;
        final gap = discTop - tester.getBottomLeft(find.text('Discard')).dy;
        expect(gap, inInclusiveRange(13, 30));
      },
    );
  }
}
