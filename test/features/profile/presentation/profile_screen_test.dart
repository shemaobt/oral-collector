import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/profile/presentation/profile_screen.dart';
import 'package:oral_collector/features/profile/presentation/widgets/sign_out_warning.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../../support/router_app.dart';

const _title = 'Ainda há gravações neste aparelho';

class _SignedInAsA extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'A', email: 'a@x.org', isPlatformAdmin: false),
  );

  @override
  Future<void> logout() async => state = const AuthState();
}

class _CountOnCue extends LocalRecordingRepository {
  _CountOnCue(super.db);
  final answer = Completer<int>();

  @override
  Future<int> countUnsentOf(String userId) => answer.future;
}

final _unsaved = InterruptedSession(
  sessionId: 's-a',
  genreId: 'g1',
  subcategoryId: null,
  totalDuration: const Duration(seconds: 30),
  startedAt: DateTime(2026, 11, 30),
  segmentCount: 1,
);

Future<void> _keep(
  AppDatabase db,
  String id, {
  required String owner,
  required String status,
}) => db
    .into(db.localRecordings)
    .insert(
      LocalRecordingsCompanion.insert(
        id: id,
        projectId: 'p1',
        genreId: 'g1',
        localFilePath: '/audio/$id.m4a',
        recordedAt: DateTime(2026, 11, 30),
        userId: Value(owner),
        uploadStatus: Value(status),
      ),
    );

Future<void> _keepSent(AppDatabase db) async {
  await _keep(db, 'a3', owner: 'A', status: 'uploaded');
  await _keep(db, 'a4', owner: 'A', status: 'verified');
}

Future<void> _quiet(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<ProviderContainer> profileOfA(
    WidgetTester tester, {
    List<InterruptedSession> unsaved = const [],
    int taps = 1,
    LocalRecordingRepository? local,
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final app = await pumpApp(
      tester,
      at: '/profile',
      auth: _SignedInAsA.new,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(
          local ?? LocalRecordingRepository(db),
        ),
        interruptedSessionsProvider.overrideWith((_) => unsaved),
      ],
      settled: false,
    );
    await _quiet(tester);
    await tester.ensureVisible(find.text('Sair'));
    for (var i = 0; i < taps; i++) {
      await tester.tap(find.text('Sair'));
    }
    await _quiet(tester);
    return app;
  }

  Future<List<String>> idsKept() async => [
    for (final r in await db.select(db.localRecordings).get()) r.id,
  ];

  group('«Sair» with recordings of the person left on the device', () {
    setUp(() async {
      await _keep(db, 'a1', owner: 'A', status: 'uploading');
      await _keep(db, 'a2', owner: 'A', status: 'failed_exhausted');
      await _keepSent(db);
      await _keep(db, 'b1', owner: 'B', status: 'local');
    });

    testWidgets('counts only that person\'s recordings', (tester) async {
      await profileOfA(tester, unsaved: [_unsaved]);

      expect(find.text(_title), findsOneWidget);
      expect(
        find.text(
          '2 gravações ainda não foram enviadas e 1 não foi salva. Elas ficam '
          'guardadas aqui e só seguem quando você entrar de novo neste '
          'aparelho.',
        ),
        findsOneWidget,
      );
      AppButton button(String label) =>
          tester.widget(find.widgetWithText(AppButton, label));
      expect(button('Cancelar').tone, HandCutButtonTone.quietOnCard);
      expect(button('Sair mesmo assim').tone, HandCutButtonTone.danger);
    });

    testWidgets('a double tap opens one window', (tester) async {
      final local = _CountOnCue(db);
      await profileOfA(tester, unsaved: [_unsaved], taps: 2, local: local);
      local.answer.complete(2);
      await _quiet(tester);

      expect(find.text(_title), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await _quiet(tester);
      expect(find.text(_title), findsNothing);
    });

    testWidgets('«Cancelar» closes it and keeps the person signed in', (
      tester,
    ) async {
      final app = await profileOfA(tester, unsaved: [_unsaved]);

      await tester.tap(find.text('Cancelar'));
      await _quiet(tester);

      expect(find.text(_title), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(app.read(authNotifierProvider).currentUser?.id, 'A');
    });

    testWidgets('«Sair mesmo assim» signs out and deletes nothing', (
      tester,
    ) async {
      final app = await profileOfA(tester, unsaved: [_unsaved]);

      await tester.tap(find.text('Sair mesmo assim'));
      await _quiet(tester);

      expect(app.read(authNotifierProvider).isAuthenticated, isFalse);
      expect(find.byType(ProfileScreen), findsNothing);
      expect(
        app.read(routerProvider).routeInformationProvider.value.uri.path,
        '/login',
      );
      expect(
        await tester.runAsync(idsKept),
        unorderedEquals(['a1', 'a2', 'a3', 'a4', 'b1']),
      );
    });
  });

  testWidgets('with nothing of the person kept, «Sair» leaves at once', (
    tester,
  ) async {
    await _keepSent(db);
    await _keep(db, 'b1', owner: 'B', status: 'local');

    final app = await profileOfA(tester);

    expect(find.text(_title), findsNothing);
    expect(app.read(authNotifierProvider).isAuthenticated, isFalse);
    expect(
      app.read(routerProvider).routeInformationProvider.value.uri.path,
      '/login',
    );
  });

  testWidgets('a recording not saved alone is enough to warn', (tester) async {
    await profileOfA(tester, unsaved: [_unsaved]);

    expect(find.text(_title), findsOneWidget);
    expect(
      find.text(
        '1 gravação ainda não foi salva. Ela fica guardada aqui e só segue '
        'quando você entrar de novo neste aparelho.',
      ),
      findsOneWidget,
    );
  });

  group('the sentence', () {
    final l10n = lookupAppLocalizations(const Locale('pt'));
    const one =
        'Ela fica guardada aqui e só segue quando você entrar de novo '
        'neste aparelho.';
    const many =
        'Elas ficam guardadas aqui e só seguem quando você entrar de '
        'novo neste aparelho.';

    for (final (unsent, unsaved, sentence) in [
      (1, 0, '1 gravação ainda não foi enviada. $one'),
      (2, 0, '2 gravações ainda não foram enviadas. $many'),
      (0, 1, '1 gravação ainda não foi salva. $one'),
      (0, 2, '2 gravações ainda não foram salvas. $many'),
      (1, 1, '1 gravação ainda não foi enviada e 1 não foi salva. $many'),
      (2, 1, '2 gravações ainda não foram enviadas e 1 não foi salva. $many'),
      (1, 2, '1 gravação ainda não foi enviada e 2 não foram salvas. $many'),
      (
        3,
        2,
        '3 gravações ainda não foram enviadas e 2 não foram salvas. $many',
      ),
    ]) {
      test('$unsent not sent, $unsaved not saved', () {
        expect(
          pendingOnDeviceMessage(l10n, unsent: unsent, unsaved: unsaved),
          sentence,
        );
      });
    }
  });
}
