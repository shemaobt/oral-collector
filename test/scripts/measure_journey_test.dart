import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Future<ProcessResult> measure(Map<String, String> environment) => Process.run(
  'sh',
  ['scripts/measure_journey.sh'],
  environment: {'PATH': Platform.environment['PATH']!, ...environment},
  includeParentEnvironment: false,
);

void main() {
  const account = {
    'JOURNEY_EMAIL': 'someone@example.com',
    'JOURNEY_PASSWORD': 'secret',
  };

  test('refuses to run without the address of a local API', () async {
    final result = await measure(account);

    expect(result.exitCode, 1);
    expect(
      result.stderr,
      'BACKEND_URL is required: without it the build talks to production.\n',
    );
  });

  test('refuses to run against production', () async {
    final result = await measure({
      'BACKEND_URL': 'https://tripod-backend.shemaywam.com',
      ...account,
    });

    expect(result.exitCode, 1);
    expect(
      result.stderr,
      'BACKEND_URL must be a local API (localhost, 127.x, 10.x, 172.16-31.x or 192.168.x): https://tripod-backend.shemaywam.com is not.\n',
    );
  });

  for (final missing in account.keys) {
    test('refuses to run without $missing', () async {
      final result = await measure({
        'BACKEND_URL': 'http://10.0.2.2:8036',
        ...{...account}..remove(missing),
      });

      expect(result.exitCode, 1);
      expect(
        result.stderr,
        'JOURNEY_EMAIL and JOURNEY_PASSWORD are required: the test account signs in.\n',
      );
    });
  }
}
