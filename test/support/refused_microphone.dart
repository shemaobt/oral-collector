import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart' show RecordPlatform;

class RefusedMicrophone extends Mock implements RecordPlatform {
  bool granted = false;
  final asked = <bool>[];

  @override
  Future<void> create(String recorderId) async {}

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async {
    asked.add(request);
    return granted;
  }

  @override
  Future<void> dispose(String recorderId) async {}
}

RefusedMicrophone refuseMicrophone(void Function(void Function()) addTearDown) {
  final platform = RecordPlatform.instance;
  final refused = RefusedMicrophone();
  RecordPlatform.instance = refused;
  addTearDown(() => RecordPlatform.instance = platform);
  return refused;
}
