import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('upload_ipa_test_');
    Process.runSync('git', ['init', '-q'], workingDirectory: root.path);
    File('scripts/upload_ipa.sh').copySync('${root.path}/upload_ipa.sh');
    final xcrun = File('${root.path}/bin/xcrun')
      ..createSync(recursive: true)
      ..writeAsStringSync(r'''
#!/bin/sh
while [ "$1" != -f ]; do shift; done
echo "sent $2"
''');
    Process.runSync('chmod', ['+x', xcrun.path]);
  });

  tearDown(() => root.deleteSync(recursive: true));

  ProcessResult upload() => Process.runSync(
    'bash',
    ['upload_ipa.sh', 'apple', 'someone@example.com', 'secret'],
    workingDirectory: root.path,
    environment: {'PATH': '${root.path}/bin:${Platform.environment['PATH']}'},
  );

  test('sends the newest build, whatever the app is called inside', () {
    for (final (name, day) in [
      ('A first by name', 1),
      ('oral_collector', 2),
      ('Oral Collector', 3),
    ]) {
      File('${root.path}/build/ios/ipa/$name.ipa')
        ..createSync(recursive: true)
        ..setLastModifiedSync(DateTime(2026, 12, day));
    }

    expect(
      upload().stdout,
      contains('sent build/ios/ipa/Oral Collector.ipa\n'),
    );
  });

  test('with no build it says so and sends nothing', () {
    final result = upload();

    expect(result.exitCode, 1);
    expect(result.stdout, startsWith('Error: no IPA in build/ios/ipa.'));
  });
}
