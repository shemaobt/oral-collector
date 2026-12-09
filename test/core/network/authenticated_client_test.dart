import 'dart:async' show Completer, unawaited;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockHttpClient extends Mock implements http.Client {}

void main() {
  group('put scheme enforcement (ENG-132)', () {
    late MockSecureStorage storage;

    setUp(() {
      storage = MockSecureStorage();
    });

    test('put recusa URL http não-loopback sem emitir requisição', () async {
      var sent = false;
      final client = MockClient((request) async {
        sent = true;
        return http.Response('', 200);
      });
      final auth = AuthenticatedClient(client: client, storage: storage);

      await expectLater(
        auth.put('http://example.com/x', headers: const {}),
        throwsArgumentError,
      );
      expect(sent, isFalse);
    });

    test('put aceita https', () async {
      final client = MockClient((request) async => http.Response('ok', 200));
      final auth = AuthenticatedClient(client: client, storage: storage);

      final res = await auth.put('https://example.com/x', headers: const {});
      expect(res.statusCode, 200);
    });

    test('put aceita http em loopback de dev', () async {
      final client = MockClient((request) async => http.Response('ok', 200));
      final auth = AuthenticatedClient(client: client, storage: storage);

      final res = await auth.put('http://localhost:8080/x', headers: const {});
      expect(res.statusCode, 200);
    });

    test('put resolve caminho relativo contra o baseUrl https', () async {
      String? seenUrl;
      final client = MockClient((request) async {
        seenUrl = request.url.toString();
        return http.Response('ok', 200);
      });
      final auth = AuthenticatedClient(client: client, storage: storage);

      final res = await auth.put('/api/oc/x', headers: const {});
      expect(res.statusCode, 200);
      expect(seenUrl, startsWith('https://'));
      expect(seenUrl, endsWith('/api/oc/x'));
    });
  });

  group('token refresh coalescing (ENG-136)', () {
    late _MockHttpClient client;
    late MockSecureStorage storage;

    setUpAll(() {
      registerFallbackValue(Uri.parse('https://example.com'));
    });

    setUp(() {
      client = _MockHttpClient();
      storage = MockSecureStorage();
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => 't');
    });

    test('401s concorrentes aguardam o refresh e TODAS fazem retry (200) — '
        'nenhuma é pulada', () async {
      var refreshed = false;
      final gate = Completer<void>();
      when(() => client.get(any(), headers: any(named: 'headers'))).thenAnswer(
        (_) async => refreshed
            ? http.Response('ok', 200)
            : http.Response('unauthorized', 401),
      );

      final authClient = AuthenticatedClient(
        client: client,
        storage: storage,
        refreshToken: () async {
          await gate.future;
          refreshed = true;
          return true;
        },
      );

      final inflight = [
        authClient.get('/a'),
        authClient.get('/b'),
        authClient.get('/c'),
      ];
      // Hold the refresh in-flight: with the old _isRefreshing guard, concurrent
      // requests would see "already refreshing", skip the retry, and return 401.
      await pumpEventQueue();
      gate.complete();
      final responses = await Future.wait(inflight);

      expect(responses.map((r) => r.statusCode), everyElement(200));
    });
  });

  group('a call with no answer stops (ENG-3543)', () {
    late MockSecureStorage storage;
    late int sent;

    setUp(() {
      storage = MockSecureStorage();
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => 't');
      sent = 0;
    });

    http.Client silent() => MockClient((_) {
      sent++;
      return Completer<http.Response>().future;
    });

    List<Object> outcomeOf(Future<http.Response> call) {
      final outcome = <Object>[];
      unawaited(
        call.then<void>(
          (r) => outcome.add(r.statusCode),
          onError: (Object e) => outcome.add(e),
        ),
      );
      return outcome;
    }

    final calls = <String, Future<http.Response> Function(AuthenticatedClient)>{
      'read': (c) => c.get('/a'),
      'create': (c) => c.post('/a', body: {'k': 'v'}),
      'change': (c) => c.patch('/a', body: {'k': 'v'}),
      'delete': (c) => c.delete('/a'),
    };

    for (final MapEntry(key: name, value: call) in calls.entries) {
      testWidgets('a $name ends with the timeout error at 30 s, sent once', (
        tester,
      ) async {
        final auth = AuthenticatedClient(client: silent(), storage: storage);
        final outcome = outcomeOf(call(auth));

        await tester.pump(const Duration(seconds: 29));
        expect(outcome, isEmpty);
        await tester.pump(const Duration(seconds: 1));

        expect(outcome, [isA<TimeoutException>()]);
        await tester.pump(const Duration(minutes: 5));
        expect(sent, 1);
      });
    }

    testWidgets('a put of audio to storage is not stopped at 30 s', (
      tester,
    ) async {
      final answer = Completer<http.Response>();
      final auth = AuthenticatedClient(
        client: MockClient((_) => answer.future),
        storage: storage,
      );
      final outcome = outcomeOf(
        auth.put('https://storage.example.com/a', headers: const {}),
      );

      await tester.pump(const Duration(minutes: 5));
      expect(outcome, isEmpty);
      answer.complete(http.Response('', 200));
      await tester.pump();

      expect(outcome, [200]);
    });

    testWidgets('the try after a renewed session has its own 30 s', (
      tester,
    ) async {
      final auth = AuthenticatedClient(
        client: MockClient((_) async {
          sent++;
          if (sent > 1) return Completer<http.Response>().future;
          await Future<void>.delayed(const Duration(seconds: 20));
          return http.Response('', 401);
        }),
        storage: storage,
        refreshToken: () async => true,
      );
      final outcome = outcomeOf(auth.get('/a'));

      await tester.pump(const Duration(seconds: 20));
      await tester.pump(const Duration(seconds: 29));
      expect(outcome, isEmpty);
      await tester.pump(const Duration(seconds: 1));

      expect(outcome, [isA<TimeoutException>()]);
      expect(sent, 2);
    });
  });
}
