import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/observability/api_error_reporter.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';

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
      return null;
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

  for (final level in ErrorLevel.values) {
    final stopped = {ErrorLevel.error: false, ErrorLevel.fatal: true}[level];
    test('a report at ${level.name} posts [fatal, stack]: $stopped', () async {
      await h.report(StateError('boom'), null, level);

      expect(h.posts.map((p) => [p['fatal'], p['stack']]), [
        if (stopped != null) [stopped, ''],
      ]);
    });
  }

  final drops = <String, void Function(_Harness)>{
    'nobody signed in': (h) => h.signedIn = false,
    'no internet': (h) => h.online = false,
    'a debug build': (h) => h.debugBuild = true,
    'a post that times out': (h) => h.sendFailure = StateError('slow'),
  };
  drops.forEach((name, close) {
    test('$name sends nothing and throws nothing', () async {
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
    'an e-mail': 'rui.k+x@mail.example.com',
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
      expect(body, isNot(contains(r'$1')));
    });
  });

  test(
    'a 40 000 character stack and 900 character message fit 16 384 bytes',
    () async {
      final stack = StackTrace.fromString(
        List.generate(
          2000,
          (i) => '#$i frame_$i €€€€€€€€€€€€€€€€€€€€',
        ).join('\n'),
      );

      final watch = Stopwatch()..start();
      await h.report(Exception('a' * 40000), stack);
      expect(watch.elapsed, lessThan(const Duration(milliseconds: 500)));

      final body = h.posts.single;
      expect(utf8.encode(jsonEncode(body)).length, lessThan(16384));
      expect(body['stack'], startsWith('#0 frame_0'));
      expect((body['message'] as String).length, 500);
      expect((body['stack'] as String).length, greaterThan(500));
    },
  );
}
