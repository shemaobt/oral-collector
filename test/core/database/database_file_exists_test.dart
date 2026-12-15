import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/connection/native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory docs;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('database_file_exists_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    addTearDown(() {
      Process.runSync('chmod', ['755', docs.path]);
      docs.deleteSync(recursive: true);
    });
  });

  test('is false in a readable folder with no database file', () async {
    expect(await databaseFileExists(), isFalse);
  });

  test('is true when the database file is there', () async {
    File('${docs.path}/oral_collector.sqlite').writeAsStringSync('');
    expect(await databaseFileExists(), isTrue);
  });

  test(
    'fails, rather than say no file, when the folder cannot be read',
    () async {
      File('${docs.path}/oral_collector.sqlite').writeAsStringSync('');
      Process.runSync('chmod', ['000', docs.path]);
      await expectLater(
        databaseFileExists(),
        throwsA(isA<FileSystemException>()),
      );
    },
    skip: Platform.isWindows,
  );
}
