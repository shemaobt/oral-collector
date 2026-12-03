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
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

Future<void> _quiet(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

final _deleteButton = find.widgetWithText(AppButton, 'Excluir conta');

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

  Future<ProviderContainer> profile(
    WidgetTester tester, {
    bool refuses = false,
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final app = await pumpApp(
      tester,
      at: '/profile',
      auth: _SignedIn.new,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(
          LocalRecordingRepository(db),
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
}
