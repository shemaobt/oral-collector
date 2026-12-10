import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';

const _mb = 1024 * 1024;

void main() {
  Future<int> minutesLeftWith(int freeMb) async {
    final guard = StorageGuard(freeBytes: () async => freeMb * _mb);
    final check = await guard.checkBeforeStart();
    return check.estimatedSeconds ~/ 60;
  }

  test(
    '60 MB free fits about 21 minutes, not the 42 of the raw space',
    () async {
      expect(await minutesLeftWith(60), 21);
    },
  );

  test('30 MB free fits about 5 minutes, where it stops by itself', () async {
    expect(await minutesLeftWith(30), 5);
  });

  test('at or under the force-stop floor nothing fits', () async {
    expect(await minutesLeftWith(20), 0);
    expect(await minutesLeftWith(5), 0);
  });
}
