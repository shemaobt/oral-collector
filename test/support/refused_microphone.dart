import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart' show RecordPlatform;

class RefusedMicrophone extends Mock implements RecordPlatform {
  @override
  Future<void> create(String recorderId) async {}

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      false;

  @override
  Future<void> dispose(String recorderId) async {}
}

void refuseMicrophone(void Function(void Function()) addTearDown) {
  final platform = RecordPlatform.instance;
  RecordPlatform.instance = RefusedMicrophone();
  addTearDown(() => RecordPlatform.instance = platform);
}
