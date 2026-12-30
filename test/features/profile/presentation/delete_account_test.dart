import 'dart:async';

import 'package:drift/drift.dart' show Value;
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
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/pressable.dart';

import '../../../support/router_app.dart';

class _SignedIn extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'A', email: 'a@x.org', isPlatformAdmin: false),
  );
}

class _AuthServer implements AuthRepository {
  _AuthServer({required this.refuses});

  final bool refuses;

  @override
  Future<void> deleteAccount(String accessToken) async {
    if (refuses) throw const ServerException(statusCode: 500);
  }

  @override
  Future<void> logout(String refreshToken) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _SlowCount extends LocalRecordingRepository {
  _SlowCount(super.db);

  final answer = Completer<int>();
  int asked = 0;

  @override
  Future<int> countUnsentOf(String userId) {
    asked++;
    return answer.future;
  }
}

Future<void> _quiet(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

final _deleteButton = find.widgetWithText(AppButton, 'Excluir conta');

const _warning =
    'Não dá para desfazer. Sua conta some, mas as gravações que você já '
    'enviou ficam nos projetos.';
const _threeUnsent =
    '3 gravações ainda não foram enviadas. Depois de excluir a conta, elas '
    'não serão enviadas.';
const _oneUnsent =
    '1 gravação ainda não foi enviada. Depois de excluir a conta, ela não '
    'será enviada.';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'a1',
      'refresh_token': 'r1',
    });
  });
  tearDown(() => db.close());

  Future<void> recorded(
    List<String> statuses, {
    String owner = 'A',
    String project = 'p1',
  }) async {
    final repo = LocalRecordingRepository(db);
    for (final (index, status) in statuses.indexed) {
      await repo.insertRecording(
        LocalRecordingsCompanion(
          id: Value('$owner-$project-$index'),
          userId: Value(owner),
          projectId: Value(project),
          genreId: const Value('g1'),
          durationSeconds: const Value(1),
          fileSizeBytes: const Value(1),
          format: const Value('m4a'),
          localFilePath: Value('/r/$owner-$project-$index.m4a'),
          uploadStatus: Value(status),
          recordedAt: Value(DateTime(2026)),
          createdAt: Value(DateTime(2026)),
        ),
      );
    }
  }

  Future<ProviderContainer> profile(
    WidgetTester tester, {
    bool refuses = false,
    bool web = false,
    LocalRecordingRepository? local,
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final app = await pumpApp(
      tester,
      at: '/profile',
      auth: _SignedIn.new,
      overrides: [
        isWebPlatformProvider.overrideWithValue(web),
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(
          local ?? LocalRecordingRepository(db),
        ),
        authRepositoryProvider.overrideWithValue(_AuthServer(refuses: refuses)),
      ],
      settled: false,
    );
    await _quiet(tester);
    final row = find.ancestor(
      of: find.text('Excluir conta'),
      matching: find.byType(Pressable),
    );
    await tester.ensureVisible(row);
    await tester.tap(row);
    await _quiet(tester);
    return app;
  }

  Future<void> toTheWord(WidgetTester tester, String typed) async {
    await tester.tap(find.text('Continuar'));
    await _quiet(tester);
    await tester.enterText(find.byType(TextField), typed);
    await _quiet(tester);
  }

  String path(ProviderContainer app) =>
      app.read(routerProvider).routeInformationProvider.value.uri.path;

  void expectStillSignedInOnProfile(ProviderContainer app) {
    expect(app.read(authNotifierProvider).isAuthenticated, isTrue);
    expect(path(app), '/profile');
  }

  testWidgets('«EXCLUI» leaves «Excluir conta» off and the person signed in', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = await profile(tester);
    await toTheWord(tester, 'EXCLUI');

    expect(
      tester.getSemantics(_deleteButton),
      isSemantics(isButton: true, isEnabled: false),
    );
    await tester.tap(_deleteButton, warnIfMissed: false);
    await _quiet(tester);

    expectStillSignedInOnProfile(app);
    semantics.dispose();
  });

  testWidgets('« excluir » lights «Excluir conta», which deletes the account '
      'and lands on sign-in', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await profile(tester);
    await toTheWord(tester, ' excluir ');

    expect(
      tester.getSemantics(_deleteButton),
      isSemantics(isButton: true, isEnabled: true),
    );
    await tester.tap(_deleteButton);
    await _quiet(tester);

    expect(app.read(authNotifierProvider).isAuthenticated, isFalse);
    expect(path(app), '/login');
    semantics.dispose();
  });

  testWidgets('a refused delete stays on Profile, signed in, and says so', (
    tester,
  ) async {
    final app = await profile(tester, refuses: true);
    await toTheWord(tester, 'EXCLUIR');

    await tester.tap(_deleteButton);
    await _quiet(tester);

    expectStillSignedInOnProfile(app);
    expect(
      find.text('Não deu para excluir a conta. Tente de novo.'),
      findsOneWidget,
    );
  });

  testWidgets('«Cancelar» in the first question changes nothing', (
    tester,
  ) async {
    final app = await profile(tester);

    await tester.tap(find.text('Cancelar'));
    await _quiet(tester);

    expectStillSignedInOnProfile(app);
    expect(find.text('Excluir sua conta?'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('«Cancelar» in the question with the field changes nothing', (
    tester,
  ) async {
    final app = await profile(tester);
    await toTheWord(tester, 'EXCLUIR');

    await tester.tap(find.text('Cancelar'));
    await _quiet(tester);

    expectStillSignedInOnProfile(app);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('on a phone the first question counts the waiting and stopped '
      'recordings that will never be sent', (tester) async {
    await recorded(['local', 'failed', 'failed_exhausted', 'uploaded']);
    await recorded(['local'], owner: 'B');
    await profile(tester);

    expect(find.text('$_warning\n\n$_threeUnsent'), findsOneWidget);
  });

  testWidgets('on the web the one question also counts the person\'s own '
      'unfinished browser sends, in every project', (tester) async {
    await recorded(['web_uploading', 'web_uploading']);
    await recorded(['web_uploading'], project: 'p2');
    await recorded(['web_uploading'], owner: 'B');
    await profile(tester, web: true);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('$_warning\n\n$_threeUnsent'), findsOneWidget);
  });

  testWidgets('on the web an unfinished browser send is warned of when '
      'deleting the account and not when signing out', (tester) async {
    await recorded(['web_uploading']);
    final app = await profile(tester, web: true);
    expect(find.text('$_warning\n\n$_oneUnsent'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await _quiet(tester);

    final signOut = find.text('Sair');
    await tester.ensureVisible(signOut);
    await tester.tap(signOut);
    await _quiet(tester);

    expect(app.read(authNotifierProvider).isAuthenticated, isFalse);
    expect(path(app), '/login');
  });

  testWidgets('with nothing unsent the question reads as before', (
    tester,
  ) async {
    await recorded(['uploaded', 'verified']);
    await profile(tester);

    expect(find.text(_warning), findsOneWidget);
  });

  testWidgets('a second tap while the recordings are being counted asks only '
      'once', (tester) async {
    final slow = _SlowCount(db);
    await profile(tester, local: slow);
    final row = find.ancestor(
      of: find.text('Excluir conta'),
      matching: find.byType(Pressable),
    );

    await tester.tap(row);
    slow.answer.complete(0);
    await _quiet(tester);

    expect(slow.asked, 1);
    expect(find.text('Excluir sua conta?'), findsOneWidget);
  });
}
