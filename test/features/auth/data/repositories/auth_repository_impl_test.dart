import 'dart:async' show Completer, unawaited;
import 'dart:convert';
import 'dart:io' show Directory, File, SocketException;

import 'package:cross_file/cross_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/auth/data/repositories/auth_repository_impl.dart';

class _MockHttpClient extends Mock implements http.Client {}

void main() {
  late _MockHttpClient client;
  late AuthRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  setUp(() {
    client = _MockHttpClient();
    repo = AuthRepositoryImpl(client: client);
  });

  void stubPost(Object body, int status) {
    when(
      () => client.post(
        any(),
        headers: any(named: 'headers'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => http.Response(jsonEncode(body), status));
  }

  const user = {'id': 'u-1', 'email': 'a@b.com'};
  const tokens = {'access_token': 'at', 'refresh_token': 'rt'};

  group('login', () {
    test('throws a catchable ParseException when the access token is the '
        'wrong type', () async {
      stubPost({
        'user': user,
        'tokens': {'access_token': 123, 'refresh_token': 'rt'},
      }, 200);

      await expectLater(
        repo.login('a@b.com', 'pw'),
        throwsA(
          isA<ParseException>().having((e) => e.field, 'field', 'access_token'),
        ),
      );
    });

    test('throws a catchable ParseException when the tokens object is '
        'missing', () async {
      stubPost({'user': user}, 200);

      await expectLater(
        repo.login('a@b.com', 'pw'),
        throwsA(
          isA<ParseException>().having((e) => e.field, 'field', 'tokens'),
        ),
      );
    });

    test('returns the user and tokens on success', () async {
      stubPost({'user': user, 'tokens': tokens}, 200);

      final result = await repo.login('a@b.com', 'pw');

      expect(result.accessToken, 'at');
      expect(result.refreshToken, 'rt');
      expect(result.user.id, 'u-1');
    });

    final refusals = <int, TypeMatcher<AppException>>{
      401: isA<UnauthorizedException>(),
      403: isA<ForbiddenException>(),
      422: isA<ValidationException>(),
      500: isA<ServerException>(),
    };
    for (final MapEntry(key: status, value: type) in refusals.entries) {
      test('a $status refusal throws the type its status names', () async {
        stubPost({'detail': 'refused'}, status);

        await expectLater(repo.login('a@b.com', 'pw'), throwsA(type));
      });
    }

    test(
      'throws a NetworkException when the server cannot be reached',
      () async {
        when(
          () => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenThrow(http.ClientException('Connection refused'));

        await expectLater(
          repo.login('a@b.com', 'pw'),
          throwsA(isA<NetworkException>()),
        );
      },
    );

    testWidgets('gives up with a TimeoutException when the server never '
        'answers', (tester) async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) => Completer<http.Response>().future);

      Object? failure;
      unawaited(
        repo
            .login('a@b.com', 'pw')
            .then<void>((_) {}, onError: (Object e) => failure = e),
      );
      await tester.pump(const Duration(seconds: 30));

      expect(failure, isA<TimeoutException>());
    });
  });

  group('signup', () {
    test('throws a catchable ParseException when the tokens object is '
        'missing', () async {
      stubPost({'user': user}, 201);

      await expectLater(
        repo.signup('a@b.com', 'pw', null),
        throwsA(
          isA<ParseException>().having((e) => e.field, 'field', 'tokens'),
        ),
      );
    });

    test('returns the user and tokens on success', () async {
      stubPost({'user': user, 'tokens': tokens}, 201);

      final result = await repo.signup('a@b.com', 'pw', null);

      expect(result.accessToken, 'at');
      expect(result.refreshToken, 'rt');
    });

    final refusals = <int, TypeMatcher<AppException>>{
      409: isA<ConflictException>(),
      400: isA<ValidationException>(),
      422: isA<ValidationException>(),
      500: isA<ServerException>(),
    };
    for (final MapEntry(key: status, value: type) in refusals.entries) {
      test('a $status refusal throws the type its status names', () async {
        stubPost({'detail': 'refused'}, status);

        await expectLater(repo.signup('a@b.com', 'pw', 'Ana'), throwsA(type));
      });
    }

    test(
      'throws a NetworkException when the server cannot be reached',
      () async {
        when(
          () => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenThrow(const SocketException('Network is unreachable'));

        await expectLater(
          repo.signup('a@b.com', 'pw', 'Ana'),
          throwsA(isA<NetworkException>()),
        );
      },
    );

    testWidgets('gives up with a TimeoutException when the server never '
        'answers', (tester) async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) => Completer<http.Response>().future);

      Object? failure;
      unawaited(
        repo
            .signup('a@b.com', 'pw', 'Ana')
            .then<void>((_) {}, onError: (Object e) => failure = e),
      );
      await tester.pump(const Duration(seconds: 30));

      expect(failure, isA<TimeoutException>());
    });

    test('sends the name and the app key', () async {
      stubPost({'user': user, 'tokens': tokens}, 201);

      await repo.signup('a@b.com', 'pw', 'Ana');

      final sent = verify(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: captureAny(named: 'body'),
        ),
      ).captured.single;
      expect(jsonDecode(sent as String), {
        'email': 'a@b.com',
        'password': 'pw',
        'display_name': 'Ana',
        'app_key': 'oral-collector',
      });
    });
  });

  group('logout', () {
    test('posts the refresh token to /api/auth/logout without an '
        'Authorization header and completes on 204', () async {
      stubPost('', 204);

      await repo.logout('r1');

      final call = verify(
        () => client.post(
          captureAny(),
          headers: captureAny(named: 'headers'),
          body: captureAny(named: 'body'),
        ),
      )..called(1);
      final [uri, headers, body] = call.captured;
      expect((uri as Uri).path, '/api/auth/logout');
      expect(
        (headers as Map<String, String>).keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );
      expect(jsonDecode(body as String), {'refresh_token': 'r1'});
    });

    test('throws a ServerException on 500', () async {
      stubPost({'detail': 'boom'}, 500);

      await expectLater(
        repo.logout('r1'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    testWidgets('gives up with a TimeoutException when the server never '
        'answers', (tester) async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) => Completer<http.Response>().future);

      Object? failure;
      unawaited(repo.logout('r1').catchError((Object e) => failure = e));
      await tester.pump(const Duration(seconds: 30));

      expect(failure, isA<TimeoutException>());
    });
  });

  group('requestPasswordReset', () {
    test(
      'completes on 200, whether or not the e-mail has an account',
      () async {
        stubPost({'message': 'sent'}, 200);

        await expectLater(repo.requestPasswordReset('a@b.com'), completes);
      },
    );

    final refusals = <int, TypeMatcher<AppException>>{
      429: isA<ValidationException>(),
      500: isA<ServerException>(),
    };
    for (final MapEntry(key: status, value: type) in refusals.entries) {
      test('a $status refusal throws the type its status names', () async {
        stubPost({'detail': 'refused'}, status);

        await expectLater(repo.requestPasswordReset('a@b.com'), throwsA(type));
      });
    }

    test(
      'throws a NetworkException when the server cannot be reached',
      () async {
        when(
          () => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenThrow(http.ClientException('Connection refused'));

        await expectLater(
          repo.requestPasswordReset('a@b.com'),
          throwsA(isA<NetworkException>()),
        );
      },
    );

    testWidgets('gives up with a TimeoutException when the server never '
        'answers', (tester) async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) => Completer<http.Response>().future);

      Object? failure;
      unawaited(
        repo
            .requestPasswordReset('a@b.com')
            .catchError((Object e) => failure = e),
      );
      await tester.pump(const Duration(seconds: 30));

      expect(failure, isA<TimeoutException>());
    });
  });

  group('resetPassword', () {
    test(
      'sends the token and the new password, and completes on 200',
      () async {
        stubPost({'message': 'changed'}, 200);

        await repo.resetPassword('abc', '12345678');

        final body = verify(
          () => client.post(
            any(),
            headers: any(named: 'headers'),
            body: captureAny(named: 'body'),
          ),
        ).captured.single;
        expect(jsonDecode(body as String), {
          'token': 'abc',
          'password': '12345678',
        });
      },
    );

    final refusals = <int, TypeMatcher<AppException>>{
      401: isA<UnauthorizedException>(),
      400: isA<ValidationException>(),
      422: isA<ValidationException>(),
      500: isA<ServerException>(),
    };
    for (final MapEntry(key: status, value: type) in refusals.entries) {
      test('a $status refusal throws the type its status names', () async {
        stubPost({'detail': 'refused'}, status);

        await expectLater(repo.resetPassword('abc', '12345678'), throwsA(type));
      });
    }

    test(
      'throws a NetworkException when the server cannot be reached',
      () async {
        when(
          () => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenThrow(http.ClientException('Connection refused'));

        await expectLater(
          repo.resetPassword('abc', '12345678'),
          throwsA(isA<NetworkException>()),
        );
      },
    );

    testWidgets('gives up with a TimeoutException when the server never '
        'answers', (tester) async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) => Completer<http.Response>().future);

      Object? failure;
      unawaited(
        repo
            .resetPassword('abc', '12345678')
            .catchError((Object e) => failure = e),
      );
      await tester.pump(const Duration(seconds: 30));

      expect(failure, isA<TimeoutException>());
    });
  });

  group('checkResetLink', () {
    test('asks /api/auth/reset-password/validate with the token and no '
        'Authorization header', () async {
      stubPost({'valid': true}, 200);

      await repo.checkResetLink('abc');

      final [uri, headers, body] = verify(
        () => client.post(
          captureAny(),
          headers: captureAny(named: 'headers'),
          body: captureAny(named: 'body'),
        ),
      ).captured;
      expect((uri as Uri).path, '/api/auth/reset-password/validate');
      expect(
        (headers as Map<String, String>).keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );
      expect(jsonDecode(body as String), {'token': 'abc'});
    });

    for (final valid in [true, false]) {
      test('answers $valid when the server says valid: $valid', () async {
        stubPost({'valid': valid}, 200);

        expect(await repo.checkResetLink('abc'), valid);
      });
    }

    for (final unreadable in <Map<String, Object?>>[
      {},
      {'valid': null},
      {'valid': 'false'},
      {'valid': 0},
    ]) {
      test('throws instead of answering false when the answer is '
          '$unreadable', () async {
        stubPost(unreadable, 200);

        await expectLater(
          repo.checkResetLink('abc'),
          throwsA(
            isA<ParseException>().having((e) => e.field, 'field', 'valid'),
          ),
        );
      });
    }
  });

  group('uploadImage', () {
    final bytes = utf8.encode('photo-bytes');

    Future<String> sentBody(XFile photo) async {
      late String body;
      final repo = AuthRepositoryImpl(
        client: MockClient((request) async {
          body = latin1.decode(request.bodyBytes);
          return http.Response(jsonEncode({'url': 'https://cdn/p'}), 200);
        }),
      );
      expect(await repo.uploadImage('at', photo), 'https://cdn/p');
      return body;
    }

    test('a photo held in memory, as in the browser, is sent with its '
        'bytes, name and declared type', () async {
      final body = await sentBody(
        XFile.fromData(
          bytes,
          path: 'blob:http://localhost/9f1c',
          mimeType: 'image/png',
        ),
      );

      expect(body, contains('name="file"; filename="9f1c"'));
      expect(body, contains('content-type: image/png'));
      expect(body, contains('photo-bytes'));
    });

    test('a browser that names no type has it read from the name', () async {
      final body = await sentBody(
        XFile.fromData(bytes, path: 'me.png', mimeType: ''),
      );

      expect(body, contains('content-type: image/png'));
    });

    test(
      'on the phone sends the file from disk, typed by its extension',
      () async {
        final dir = Directory.systemTemp.createTempSync();
        addTearDown(() => dir.deleteSync(recursive: true));
        final file = File('${dir.path}/me.webp')..writeAsBytesSync(bytes);

        final body = await sentBody(XFile(file.path));

        expect(body, contains('name="file"; filename="me.webp"'));
        expect(body, contains('content-type: image/webp'));
        expect(body, contains('photo-bytes'));
      },
    );
  });
}
