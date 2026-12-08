import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/providers/secure_storage_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/failing_preferences.dart';

class _MockStorage extends Mock implements FlutterSecureStorage {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockReporter extends Mock implements ErrorReporter {}

class _RefusingDeletes extends FlutterSecureStorage {
  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw PlatformException(code: 'errSecIO');
}

void main() {
  late _MockStorage storage;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = _MockStorage();
  });

  ProviderContainer makeContainer() {
    final c = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test(
    'restoreSession restores the cached user from local storage so the router '
    'starts authenticated (no login flash)',
    () async {
      when(
        () => storage.read(key: 'access_token'),
      ).thenAnswer((_) async => 'tok');
      when(
        () => storage.read(key: 'cached_user'),
      ).thenAnswer((_) async => jsonEncode({'id': 'u1', 'email': 'a@b.com'}));

      final container = makeContainer();
      final notifier = container.read(authNotifierProvider.notifier);

      await notifier.restoreSession();

      expect(container.read(authNotifierProvider).isAuthenticated, isTrue);
    },
  );

  test('restoreSession restores as today when the preferences cannot be '
      'read', () async {
    when(
      () => storage.read(key: 'access_token'),
    ).thenAnswer((_) async => 'tok');
    when(
      () => storage.read(key: 'cached_user'),
    ).thenAnswer((_) async => jsonEncode({'id': 'u1', 'email': 'a@b.com'}));
    FailingPreferences.install(unreadable: true);

    final container = makeContainer();
    await container.read(authNotifierProvider.notifier).restoreSession();

    expect(container.read(authNotifierProvider).currentUser?.id, 'u1');
  });

  test(
    'restoreSession stays unauthenticated when no token is stored',
    () async {
      when(
        () => storage.read(key: 'access_token'),
      ).thenAnswer((_) async => null);

      final container = makeContainer();
      final notifier = container.read(authNotifierProvider.notifier);

      await notifier.restoreSession();

      expect(container.read(authNotifierProvider).isAuthenticated, isFalse);
    },
  );

  group('after a «Sair» the vault refused, a new person who signs in', () {
    const ana = User(id: 'u1', email: 'ana@b.com', isPlatformAdmin: false);
    const bia = User(id: 'u2', email: 'bia@b.com', isPlatformAdmin: false);
    late _MockAuthRepository repo;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      repo = _MockAuthRepository();
      when(() => repo.login('ana@b.com', 'pw')).thenAnswer(
        (_) async => (user: ana, accessToken: 'a1', refreshToken: 'r1'),
      );
      when(() => repo.login('bia@b.com', 'pw')).thenAnswer(
        (_) async => (user: bia, accessToken: 'a2', refreshToken: 'r2'),
      );
      when(() => repo.signup('bia@b.com', 'pw', null)).thenAnswer(
        (_) async => (user: bia, accessToken: 'a2', refreshToken: 'r2'),
      );
      when(() => repo.logout(any())).thenAnswer((_) async {});
    });

    ProviderContainer open() {
      final c = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(_RefusingDeletes()),
          authRepositoryProvider.overrideWithValue(repo),
          errorReporterProvider.overrideWithValue(_MockReporter()),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    AuthNotifier auth(ProviderContainer c) =>
        c.read(authNotifierProvider.notifier);

    final signsIn = <String, Future<void> Function(ProviderContainer)>{
      'in the same run': (app) => auth(app).login('bia@b.com', 'pw'),
      'after the app opens again': (_) async {
        final app = open();
        await auth(app).restoreSession();
        await auth(app).login('bia@b.com', 'pw');
      },
      'by creating an account': (app) => auth(app).signup('bia@b.com', 'pw'),
    };
    test('while the mark cannot be dropped is not signed in, and is once '
        'it can', () async {
      final app = open();
      await auth(app).login('ana@b.com', 'pw');
      await auth(app).logout();
      final heal = FailingPreferences.install();

      await auth(app).login('bia@b.com', 'pw');
      expect(app.read(authNotifierProvider).isAuthenticated, isFalse);

      heal();
      await auth(app).login('bia@b.com', 'pw');
      SharedPreferences.resetStatic();
      final reopened = open();
      await auth(reopened).restoreSession();

      expect(reopened.read(authNotifierProvider).currentUser?.id, 'u2');
    });

    for (final MapEntry(key: name, value: signInBia) in signsIn.entries) {
      test('$name is the one the next opening restores', () async {
        final app = open();
        await auth(app).login('ana@b.com', 'pw');
        await auth(app).logout();
        await signInBia(app);

        final reopened = open();
        await auth(reopened).restoreSession();

        expect(reopened.read(authNotifierProvider).currentUser?.id, 'u2');
      });
    }
  });
}
