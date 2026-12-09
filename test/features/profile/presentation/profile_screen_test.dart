import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_notifier.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_state.dart';
import 'package:oral_collector/features/profile/presentation/profile_screen.dart';
import 'package:oral_collector/features/profile/presentation/widgets/account_group.dart';
import 'package:oral_collector/features/profile/presentation/widgets/profile_header.dart';
import 'package:oral_collector/features/profile/presentation/widgets/send_group.dart';
import 'package:oral_collector/features/profile/presentation/widgets/sign_out_warning.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_switch.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';

import '../../../support/router_app.dart';
import '../../../support/upload_progress.dart';

const _title = 'Ainda há gravações neste aparelho';

class _KeepsSyncSettings extends OnlineSync {
  @override
  SyncState build() => const SyncState(
    isOnline: true,
    pendingCount: 3,
    autoRemoveAfterUpload: false,
  );

  @override
  Future<void> updateSettings(SyncSettings settings) async =>
      state = state.copyWith(
        autoUploadWifiOnly: settings.autoUploadWifiOnly,
        autoRemoveAfterUpload: settings.autoRemoveAfterUpload,
      );
}

class _SignedInAsA extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'A', email: 'a@x.org', isPlatformAdmin: false),
  );

  @override
  Future<void> logout() async => state = const AuthState();
}

class _SignedInAsBia extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(
      id: 'A',
      email: 'a@x.org',
      displayName: 'Bia',
      isPlatformAdmin: false,
    ),
  );
}

class _SignedInAsAdmin extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'A', email: 'a@x.org', isPlatformAdmin: true),
  );
}

class _NoInvites extends InviteNotifier {
  @override
  InviteState build() => const InviteState();

  @override
  Future<void> fetchInvites() async {}
}

class _RenameServer implements AuthRepository {
  _RenameServer({required this.up});

  final bool up;

  @override
  Future<User> updateMe(
    String accessToken, {
    String? displayName,
    String? avatarUrl,
  }) async {
    if (!up) throw const NetworkException();
    return User(
      id: 'A',
      email: 'a@x.org',
      displayName: displayName,
      isPlatformAdmin: false,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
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

const _ioTurn = Duration(milliseconds: 20);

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
    RecordingResult? waiting,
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
        pendingRecordingDecisionProvider.overrideWith((_) => waiting),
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

  Future<ProviderContainer> adminProfile(
    WidgetTester tester, {
    required double width,
    bool admin = true,
    bool web = true,
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final app = await pumpApp(
      tester,
      at: '/profile',
      auth: admin ? _SignedInAsAdmin.new : _SignedInAsA.new,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        isWebPlatformProvider.overrideWithValue(web),
        inviteNotifierProvider.overrideWith(_NoInvites.new),
      ],
      settled: false,
    );
    tester.view.physicalSize = Size(width, 900) * 3.0;
    await _quiet(tester);
    return app;
  }

  double top(WidgetTester tester, String text) => tester
      .getTopLeft(
        find.descendant(
          of: find.byType(ProfileScreen),
          matching: find.text(text),
        ),
      )
      .dy;

  testWidgets('progress moves only «Envio», a setting changes Perfil', (
    tester,
  ) async {
    final sync = UploadingSync();
    await pumpApp(
      tester,
      at: '/profile',
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        syncNotifierProvider.overrideWith(() => sync),
      ],
      settled: false,
    );
    await _quiet(tester);

    expect(await buildsOf<ProfileScreen>(tester, sync.advance), 0);
    expect(find.text('40%'), findsOneWidget);

    expect(await buildsOf<ProfileScreen>(tester, sync.holdForWifi), 1);
    expect(
      tester.widgetList<AppSwitch>(find.byType(AppSwitch)).first.on,
      isTrue,
    );
  });

  testWidgets('scrolled to its end, nothing of Perfil is drawn in the status '
      'bar\'s band', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 24 * 3.0);
    tester.view.viewPadding = const FakeViewPadding(top: 24 * 3.0);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(
      tester,
      at: '/profile',
      auth: _SignedInAsA.new,
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      settled: false,
    );
    tester.view.physicalSize = const Size(360, 640) * 3.0;
    await _quiet(tester);
    final restingTop = top(tester, 'Envio');
    expect(tester.getTopLeft(find.byType(RoundButton).first).dy, 30);
    expect(tester.getTopLeft(find.byType(ProfileHeader)).dy, 96);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -2000),
    );
    await tester.pump();

    expect(tester.getTopLeft(find.byType(SingleChildScrollView)).dy, 24);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, 2000),
    );
    await tester.pump();
    expect(top(tester, 'Envio'), restingTop);
  });

  testWidgets(
    'at the end of Perfil the version keeps its room above the gesture bar',
    (tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 24 * 3.0);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24 * 3.0);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      tester.platformDispatcher.localesTestValue = const [Locale('pt')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpApp(
        tester,
        at: '/profile',
        auth: _SignedInAsA.new,
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appVersionProvider.overrideWithValue('1.6.0'),
        ],
        settled: false,
      );
      tester.view.physicalSize = const Size(360, 640) * 3.0;
      await _quiet(tester);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pump();

      const barTop = 640.0 - 24;
      expect(
        barTop - tester.getRect(find.text('Versão 1.6.0')).bottom,
        greaterThanOrEqualTo(40),
      );
    },
  );

  group('the admin\'s door by platform and width', () {
    const adminLine = 'Administra a plataforma';
    const adminRow = 'Painel de administração';

    testWidgets('from 1024 px the admin has no row, and nothing waits to be '
        'sent', (tester) async {
      await adminProfile(tester, width: 1024);

      expect(top(tester, 'Perfil'), lessThan(top(tester, 'a@x.org')));
      expect(top(tester, 'a@x.org'), lessThan(top(tester, adminLine)));
      expect(top(tester, adminLine), lessThan(top(tester, 'Aparelho')));
      expect(top(tester, 'Aparelho'), lessThan(top(tester, 'Conta')));
      expect(find.text(adminRow), findsNothing);
      expect(find.text('Envio'), findsNothing);
      expect(find.text('Espaço no aparelho'), findsNothing);
    });

    testWidgets('under 1024 px the admin row comes first after the person', (
      tester,
    ) async {
      await adminProfile(tester, width: 1023);

      expect(top(tester, adminLine), lessThan(top(tester, adminRow)));
      expect(top(tester, adminRow), lessThan(top(tester, 'Aparelho')));
    });

    testWidgets('on the phone the admin has the row and no line', (
      tester,
    ) async {
      await adminProfile(tester, width: 390, web: false);

      expect(find.text(adminRow), findsOneWidget);
      expect(find.text(adminLine), findsNothing);
    });

    testWidgets('a member has neither the line nor the row', (tester) async {
      await adminProfile(tester, width: 1023, admin: false);

      expect(find.text('Aparelho'), findsOneWidget);
      expect(find.text(adminLine), findsNothing);
      expect(find.text(adminRow), findsNothing);
      expect(find.text('Envio'), findsNothing);
    });

    testWidgets('under 1024 px the web has the back disc and no title', (
      tester,
    ) async {
      await adminProfile(tester, width: 390);

      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
      expect(find.text('Perfil'), findsNothing);
    });

    testWidgets('from 1024 px the web has the title and no back disc', (
      tester,
    ) async {
      await adminProfile(tester, width: 1024);

      expect(find.bySemanticsLabel('Voltar'), findsNothing);
      expect(find.text('Perfil'), findsOneWidget);
    });

    testWidgets('the back disc of the narrow web goes to Início', (
      tester,
    ) async {
      final app = await adminProfile(tester, width: 390);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await _quiet(tester);

      expect(
        app.read(routerProvider).routeInformationProvider.value.uri.path,
        '/home',
      );
    });

    testWidgets('on a wide window the column is 720 px in the middle', (
      tester,
    ) async {
      await adminProfile(tester, width: 1280);

      final column = tester.getRect(find.byType(AccountGroup));
      final page = tester.getRect(find.byType(ProfileScreen));
      expect(column.width, 720);
      expect(column.left - page.left - 28, page.right - 12 - column.right);
    });
  });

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
      expect(button('Cancelar').tone, HandCutButtonTone.quiet);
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

  testWidgets('«Envio» says what waits and its switch keeps the Wi-Fi choice', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final app = await pumpApp(
      tester,
      at: '/profile',
      auth: _SignedInAsA.new,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        syncNotifierProvider.overrideWith(_KeepsSyncSettings.new),
        localRecordingRepositoryProvider.overrideWithValue(
          LocalRecordingRepository(db),
        ),
      ],
      settled: false,
    );
    await _quiet(tester);

    expect(find.text('3 esperando envio'), findsOneWidget);
    expect(find.text('Enviar agora'), findsOneWidget);
    final wifiOnly = find.descendant(
      of: find.byType(SendGroup),
      matching: find.byType(AppSwitch),
    );
    await tester.ensureVisible(wifiOnly);
    await tester.tap(wifiOnly);
    await _quiet(tester);

    final sync = app.read(syncNotifierProvider);
    expect(sync.autoUploadWifiOnly, isFalse);
    expect(sync.autoRemoveAfterUpload, isFalse);
    expect(tester.widget<AppSwitch>(wifiOnly).on, isFalse);
  });

  testWidgets('with no language chosen, «Idioma» names the one in use', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(
      tester,
      at: '/profile',
      auth: _SignedInAsA.new,
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      settled: false,
    );
    await _quiet(tester);

    expect(find.text('Português'), findsOneWidget);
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

  group('a form waiting for its recording', () {
    testWidgets('is kept for later as one not saved, then A signs out', (
      tester,
    ) async {
      await db
          .into(db.recordingSessions)
          .insert(
            RecordingSessionsCompanion.insert(
              id: 's-w',
              projectId: 'p1',
              genreId: 'g1',
              startedAt: DateTime(2026, 12, 1),
              userId: const Value('A'),
              status: const Value('completed'),
              segmentPathsJson: const Value('["/audio/s-w_0.wav"]'),
              finalizedAudioPath: const Value('/audio/s-w.m4a'),
            ),
          );
      final app = await profileOfA(
        tester,
        waiting: const RecordingResult(
          filePath: '/audio/s-w.m4a',
          durationSeconds: 9,
          sessionId: 's-w',
        ),
      );

      expect(
        find.text(
          '1 gravação ainda não foi salva. Ela fica guardada aqui e só segue '
          'quando você entrar de novo neste aparelho.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Sair mesmo assim'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await _quiet(tester);

      expect(app.read(authNotifierProvider).isAuthenticated, isFalse);
      expect(app.read(pendingRecordingDecisionProvider), isNull);
      final unsavedOfA = await tester.runAsync(
        () => RecordingSessionRepository(db).findCrashedSessions('A'),
      );
      expect([for (final s in unsavedOfA!) s.id], ['s-w']);
    });

    Future<(ProviderContainer, File)> withNoSession(WidgetTester tester) async {
      final dir = Directory.systemTemp.createTempSync();
      addTearDown(() => dir.deleteSync(recursive: true));
      final audio = File('${dir.path}/w.m4a')..writeAsStringSync('audio');
      final app = await profileOfA(
        tester,
        waiting: RecordingResult(filePath: audio.path, durationSeconds: 9),
      );
      expect(find.text('Descartar Gravação?'), findsOneWidget);
      return (app, audio);
    }

    testWidgets('with no session, «Cancelar» stays with the form', (
      tester,
    ) async {
      final (app, audio) = await withNoSession(tester);

      await tester.tap(find.text('Cancelar'));
      await _quiet(tester);

      expect(app.read(authNotifierProvider).currentUser?.id, 'A');
      expect(app.read(pendingRecordingDecisionProvider), isNotNull);
      expect(audio.existsSync(), isTrue);
    });

    testWidgets('with no session, «Descartar» deletes it and goes on', (
      tester,
    ) async {
      final (app, audio) = await withNoSession(tester);

      await tester.tap(find.text('Descartar'));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(_ioTurn));
        await _quiet(tester);
      }

      expect(audio.existsSync(), isFalse);
      expect(app.read(pendingRecordingDecisionProvider), isNull);
      expect(app.read(authNotifierProvider).isAuthenticated, isFalse);
    });
  });

  group('saving a new name', () {
    Future<void> rename(WidgetTester tester, {required bool up}) async {
      tester.platformDispatcher.localesTestValue = const [Locale('pt')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      FlutterSecureStorage.setMockInitialValues({'access_token': 'a1'});
      await pumpApp(
        tester,
        at: '/profile',
        auth: _SignedInAsBia.new,
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          authRepositoryProvider.overrideWithValue(_RenameServer(up: up)),
        ],
        settled: false,
      );
      await _quiet(tester);
      await tester.tap(find.text('Editar'));
      await _quiet(tester);
      await tester.enterText(find.byType(EditableText), 'Ana');
      await tester.tap(find.text('Salvar'));
      await _quiet(tester);
    }

    testWidgets('says «Nome atualizado» when it was saved', (tester) async {
      await rename(tester, up: true);

      expect(find.text('Nome atualizado'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);
    });

    testWidgets('says it failed and keeps the name it had', (tester) async {
      await rename(tester, up: false);

      expect(find.text('Nome atualizado'), findsNothing);
      expect(
        find.text('Não foi possível atualizar seu perfil. Tente novamente.'),
        findsOneWidget,
      );
      expect(find.text('Bia'), findsOneWidget);
      expect(find.text('Ana'), findsNothing);
    });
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
