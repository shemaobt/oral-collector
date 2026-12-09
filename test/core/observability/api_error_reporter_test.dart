import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/observability/api_error_reporter.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';

const _email = 'ana@example.org';

class _Harness {
  final posts = <Map<String, Object?>>[];
  var signedIn = true;
  var online = true;
  var debugBuild = false;
  var now = DateTime.utc(2026, 12, 9, 10);
  Object? sendFailure;

  late final ApiErrorReporter reporter = ApiErrorReporter(
    send: (body) async {
      if (sendFailure != null) throw sendFailure!;
      posts.add(body);
    },
    isSignedIn: () => signedIn,
    isOnline: () async => online,
    now: () => now,
    isDebugBuild: () => debugBuild,
    appVersion: '1.6.0',
    platform: 'android',
    platformVersion: '14',
  );

  Future<void> report(
    Object error, [
    StackTrace? stack,
    ErrorLevel level = ErrorLevel.error,
  ]) async {
    reporter.reportError(error, stack, level: level);
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Harness h;
  setUp(() => h = _Harness());

  test('a reported error posts the fields the route needs', () async {
    await h.report(StateError('boom'), StackTrace.fromString('#0 main'));

    expect(h.posts, hasLength(1));
    expect(h.posts.single, {
      'app': 'oral-collector',
      'app_version': '1.6.0',
      'platform': 'android',
      'platform_version': '14',
      'error_type': 'StateError',
      'message': 'Bad state: boom',
      'stack': '#0 main',
      'fatal': false,
      'occurred_at': '2026-12-09T10:00:00.000Z',
    });
  });

  test(
    'a fatal error with no stack posts fatal, cut message, empty stack',
    () async {
      await h.report(Exception('a' * 900), null, ErrorLevel.fatal);

      expect(h.posts.single['fatal'], isTrue);
      expect((h.posts.single['message'] as String).length, 500);
      expect(h.posts.single['stack'], '');
    },
  );

  test('a failing post throws nothing', () async {
    h.sendFailure = TimeoutException('slow');

    await h.report(StateError('boom'));

    expect(h.posts, isEmpty);
  });

  final gates = <String, void Function(_Harness)>{
    'nobody signed in': (h) => h.signedIn = false,
    'no internet': (h) => h.online = false,
    'a debug build': (h) => h.debugBuild = true,
  };
  gates.forEach((name, close) {
    test('$name sends nothing', () async {
      close(h);

      await h.report(StateError('boom'));

      expect(h.posts, isEmpty);
    });
  });

  test('the same error posts once a minute, another error at once', () async {
    await h.report(StateError('boom'));
    h.now = h.now.add(const Duration(seconds: 59));
    await h.report(StateError('boom'));
    await h.report(StateError('bang'));
    expect(h.posts, hasLength(2));

    h.now = h.now.add(const Duration(seconds: 2));
    await h.report(StateError('boom'));
    expect(h.posts, hasLength(3));
  });

  final secrets = <String, String>{
    'the signed-in e-mail': _email,
    "another person's e-mail": 'rui.k+x@mail.example.com',
    'a bearer token': 'Bearer abc.def.ghi',
    'a cut-off refresh response':
        '{"access_token":"s3cr3t1","refresh_token":"s3cr3t2',
    'a password field': 'password=hunter2&x=1',
    'a bare JWT': 'eyJhbGciOi.eyJzdWIiOi.sig',
  };
  secrets.forEach((name, secret) {
    test('$name is taken out of the message and stack', () async {
      await h.report(
        FormatException('failed near $secret end'),
        StackTrace.fromString('#0 at $secret'),
      );

      final body = jsonEncode(h.posts.single);
      for (final leak in ['s3cr3t', 'hunter2', 'abc.def', 'eyJ', '@']) {
        expect(body, isNot(contains(leak)));
      }
      expect(h.posts.single['message'], contains('failed near'));
    });
  });

  test('a 40 000 character stack posts a body under 16 384 bytes', () async {
    final stack = StackTrace.fromString(
      List.generate(
        2000,
        (i) => '#$i frame_$i €€€€€€€€€€€€€€€€€€€€',
      ).join('\n'),
    );
    expect(stack.toString().length, greaterThan(40000));

    await h.report(StateError('boom'), stack);

    final body = h.posts.single;
    expect(utf8.encode(jsonEncode(body)).length, lessThan(16384));
    expect(body['stack'], startsWith('#0 frame_0'));
    expect((body['stack'] as String).length, greaterThan(500));
  });
}
