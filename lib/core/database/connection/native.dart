import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<File> _databaseFile() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  return File(p.join(dbFolder.path, 'oral_collector.sqlite'));
}

QueryExecutor openConnection() {
  return LazyDatabase(() async {
    return NativeDatabase.createInBackground(await _databaseFile());
  });
}

Future<bool> databaseFileExists() async {
  final file = await _databaseFile();
  await file.parent.list().drain<void>();
  return file.exists();
}
