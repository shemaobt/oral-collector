import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oral_collector/core/providers/http_client_provider.dart';
import 'package:oral_collector/features/app_version/app_version_providers.dart';
import 'package:oral_collector/features/app_version/data/store_listing.dart';
import 'package:oral_collector/features/app_version/domain/store_builds.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';

const _answer = {
  'ios': {'newest': 2000100, 'minimum': 0},
  'android': {'newest': 2000200, 'minimum': 7},
};

MockClient _serving(Object? body, {int status = 200}) => MockClient(
  (request) async => request.url.path == '/api/oc/builds'
      ? http.Response(jsonEncode(body), status)
      : http.Response('', 404),
);

Future<StoreBuilds?> _read({
  required http.Client client,
  int build = 2000001,
  bool web = false,
  TargetPlatform platform = TargetPlatform.android,
}) {
  if (platform != defaultTargetPlatform) {
    debugDefaultTargetPlatformOverride = platform;
  }
  final container = ProviderContainer(
    overrides: [
      httpClientProvider.overrideWithValue(client),
      appBuildProvider.overrideWithValue(build),
      isWebPlatformProvider.overrideWithValue(web),
    ],
  );
  addTearDown(() {
    container.dispose();
    debugDefaultTargetPlatformOverride = null;
  });
  return container.read(storeBuildsProvider.future);
}

void main() {
  group('isBehindNewest', () {
    const builds = StoreBuilds(newest: 2000100, minimum: 0);

    test('a build below the newest is behind', () {
      expect(isBehindNewest(2000099, builds), isTrue);
    });

    test('a build equal to or above the newest is not behind', () {
      expect(isBehindNewest(2000100, builds), isFalse);
      expect(isBehindNewest(2000101, builds), isFalse);
    });

    test('a newest of 0 puts nobody behind', () {
      expect(
        isBehindNewest(1, const StoreBuilds(newest: 0, minimum: 0)),
        isFalse,
      );
    });

    test('a build made without a build number is never behind', () {
      expect(isBehindNewest(0, builds), isFalse);
    });
  });

  group('isBelowMinimum', () {
    const builds = StoreBuilds(newest: 2000200, minimum: 2000100);

    test('only a build below the minimum is below it', () {
      expect(isBelowMinimum(2000099, builds), isTrue);
      expect(isBelowMinimum(2000100, builds), isFalse);
    });

    test('a build made without a build number is never below it', () {
      expect(isBelowMinimum(0, builds), isFalse);
    });
  });

  group('storeBuildsProvider', () {
    test('reads the builds of this phone\'s platform', () async {
      expect(
        await _read(client: _serving(_answer)),
        const StoreBuilds(newest: 2000200, minimum: 7),
      );
      expect(
        await _read(client: _serving(_answer), platform: TargetPlatform.iOS),
        const StoreBuilds(newest: 2000100, minimum: 0),
      );
    });

    test('a failed answer gives nothing', () async {
      expect(await _read(client: _serving(_answer, status: 500)), isNull);
      expect(
        await _read(
          client: MockClient((_) async => throw http.ClientException('off')),
        ),
        isNull,
      );
      expect(
        await _read(
          client: MockClient((_) async => throw const HandshakeException()),
        ),
        isNull,
      );
    });

    test('an empty or malformed answer gives nothing', () async {
      expect(await _read(client: _serving(null)), isNull);
      expect(await _read(client: _serving({'ios': 'x'})), isNull);
      expect(await _read(client: _serving({'ios': _answer['ios']})), isNull);
      expect(
        await _read(
          client: _serving({
            'android': {'newest': 2000200, 'minimum': '7'},
          }),
        ),
        isNull,
      );
      expect(
        await _read(client: MockClient((_) async => http.Response('<', 200))),
        isNull,
      );
    });

    testWidgets('a slow answer gives nothing', (tester) async {
      StoreBuilds? result = const StoreBuilds(newest: 1, minimum: 1);
      var done = false;
      unawaited(
        _read(
          client: MockClient((_) => Completer<http.Response>().future),
        ).then((value) {
          result = value;
          done = true;
        }),
      );
      await tester.pump(const Duration(seconds: 6));
      expect(done, isTrue);
      expect(result, isNull);
    });

    test('on the web nothing is asked', () async {
      var asked = false;
      final client = MockClient((_) async {
        asked = true;
        return http.Response(jsonEncode(_answer), 200);
      });
      expect(await _read(client: client, web: true), isNull);
      expect(asked, isFalse);
    });

    test('a build made without a build number asks nothing', () async {
      var asked = false;
      final client = MockClient((_) async {
        asked = true;
        return http.Response(jsonEncode(_answer), 200);
      });
      expect(await _read(client: client, build: 0), isNull);
      expect(asked, isFalse);
    });
  });

  test('the store listing is the app\'s own, per platform', () {
    expect(
      storeListingUri(TargetPlatform.iOS),
      Uri.parse('https://apps.apple.com/app/id6759813650'),
    );
    expect(
      storeListingUri(TargetPlatform.android),
      Uri.parse(
        'https://play.google.com/store/apps/details?id=com.shema.oralCollector',
      ),
    );
  });
}
