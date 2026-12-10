import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';

class _MockClient extends Mock implements AuthenticatedClient {}

const _nonAdminAuthState = AuthState(
  currentUser: User(id: 'u-1', email: 'a@b.com', isPlatformAdmin: false),
);

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier([this._initial = _nonAdminAuthState]);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _Session extends AuthNotifier {
  @override
  AuthState build() => const AuthState();

  void signIn(String id, {bool admin = false}) => state = AuthState(
    currentUser: User(id: id, email: '$id@x.org', isPlatformAdmin: admin),
  );

  void signOut() => state = const AuthState();
}

void main() {
  late _MockClient client;

  setUp(() {
    client = _MockClient();
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [
        authenticatedClientProvider.overrideWithValue(client),
        authNotifierProvider.overrideWith(_FakeAuthNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  ProviderContainer containerWith({required bool admin}) {
    final container = ProviderContainer(
      overrides: [
        authenticatedClientProvider.overrideWithValue(client),
        authNotifierProvider.overrideWith(
          () => _FakeAuthNotifier(
            AuthState(
              currentUser: User(
                id: 'u-1',
                email: 'a@b.com',
                isPlatformAdmin: admin,
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('parses project roles from a well-formed response', () async {
    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response('{"project_roles": {"p-1": "manager"}}', 200),
    );
    final container = makeContainer();

    await container.read(roleNotifierProvider.notifier).fetchRolesForProjects([
      'p-1',
    ]);

    final state = container.read(roleNotifierProvider);
    expect(state.projectRoles, {'p-1': 'manager'});
    expect(state.isProjectManager('p-1'), isTrue);
  });

  test('degrades to empty roles without throwing when a role value is '
      'malformed', () async {
    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response('{"project_roles": {"p-1": 123}}', 200),
    );
    final container = makeContainer();

    await container.read(roleNotifierProvider.notifier).fetchRolesForProjects([
      'p-1',
    ]);

    final state = container.read(roleNotifierProvider);
    expect(state.projectRoles, isEmpty);
    expect(state.isProjectManager('p-1'), isFalse);
  });

  group('isPlatformAdminProvider', () {
    test('is true when the authenticated user is a platform admin', () {
      final container = containerWith(admin: true);
      expect(container.read(isPlatformAdminProvider), isTrue);
    });

    test('is false when the authenticated user is not a platform admin', () {
      final container = containerWith(admin: false);
      expect(container.read(isPlatformAdminProvider), isFalse);
    });

    test('is false when no user is authenticated', () {
      final container = ProviderContainer(
        overrides: [
          authenticatedClientProvider.overrideWithValue(client),
          authNotifierProvider.overrideWith(
            () => _FakeAuthNotifier(const AuthState()),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(isPlatformAdminProvider), isFalse);
    });
  });

  group('canCreateProjectProvider', () {
    test('is true for a platform admin even without any project roles', () {
      final container = containerWith(admin: true);
      expect(container.read(canCreateProjectProvider), isTrue);
    });

    test('is true for a non-admin who manages at least one project', () async {
      when(() => client.get(any())).thenAnswer(
        (_) async =>
            http.Response('{"project_roles": {"p-1": "manager"}}', 200),
      );
      final container = containerWith(admin: false);
      await container.read(roleNotifierProvider.notifier).fetchRolesForProjects(
        ['p-1'],
      );
      expect(container.read(canCreateProjectProvider), isTrue);
    });

    test('is false for a non-admin with no manager role', () {
      final container = containerWith(admin: false);
      expect(container.read(canCreateProjectProvider), isFalse);
    });
  });

  group('the roles follow the signed-in person', () {
    late List<Future<http.Response>> answers;
    late ProviderContainer container;

    setUp(() {
      answers = [];
      when(() => client.get(any())).thenAnswer((_) => answers.removeAt(0));
      container = ProviderContainer(
        overrides: [
          authenticatedClientProvider.overrideWithValue(client),
          authNotifierProvider.overrideWith(_Session.new),
        ],
      );
      addTearDown(container.dispose);
    });

    Future<void> signIn(String id, String roles, {bool admin = false}) async {
      container.read(authNotifierProvider.notifier) as _Session
        ..signOut()
        ..signIn(id, admin: admin);
      answers.add(Future.value(http.Response(roles, 200)));
      await container.read(roleNotifierProvider.notifier).fetchRolesForProjects(
        ['p1'],
      );
    }

    bool canCreate() => container.read(canCreateProjectProvider);
    bool canManage(String id) =>
        container.read(roleNotifierProvider.notifier).canManageProject(id);

    test('a member after an admin cannot create; a manager after a member '
        'can', () async {
      await signIn(
        'admin',
        '{"project_roles": {"p1": "manager"}}',
        admin: true,
      );
      await signIn('member', '{"project_roles": {"p1": "member"}}');
      expect((canCreate(), canManage('p1')), (false, false));

      await signIn('manager', '{"project_roles": {"p1": "manager"}}');
      expect((canCreate(), canManage('p1')), (true, true));
    });

    test('the next person gets their own roles from the server', () async {
      await signIn('ana', '{"project_roles": {"p1": "manager"}}');
      await signIn('bia', '{"project_roles": {"p2": "manager"}}');
      expect((canManage('p1'), canManage('p2')), (false, true));
    });

    test('until their roles arrive, and when the fetch fails, the next person '
        'has the lesser permission, never an earlier one\'s', () async {
      await signIn('ana', '{"project_roles": {"p1": "manager"}}');

      final session = container.read(authNotifierProvider.notifier) as _Session;
      final roles = container.read(roleNotifierProvider.notifier);
      Future<void> pendingFetch(String id, Completer<http.Response> answer) {
        session
          ..signOut()
          ..signIn(id);
        answers.add(answer.future);
        return roles.fetchRolesForProjects(['p1']);
      }

      final caio = Completer<http.Response>();
      final caioFetch = pendingFetch('caio', caio);
      final bia = Completer<http.Response>();
      final biaFetch = pendingFetch('bia', bia);
      expect((canCreate(), canManage('p1')), (false, false));

      caio.complete(http.Response('{"project_roles": {"p1": "manager"}}', 200));
      await caioFetch;
      expect((canCreate(), canManage('p1')), (false, false));

      bia.complete(http.Response('boom', 500));
      await biaFetch;
      expect((canCreate(), canManage('p1')), (false, false));
    });
  });
}
