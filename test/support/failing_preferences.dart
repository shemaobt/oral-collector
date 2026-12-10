import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class FailingPreferences extends SharedPreferencesStorePlatform {
  FailingPreferences._(this._disk, {required this.unreadable});

  final SharedPreferencesStorePlatform _disk;
  final bool unreadable;

  static void Function() install({bool unreadable = false}) {
    final disk = SharedPreferencesStorePlatform.instance;
    SharedPreferencesStorePlatform.instance = FailingPreferences._(
      disk,
      unreadable: unreadable,
    );
    void heal() => SharedPreferencesStorePlatform.instance = disk;
    addTearDown(heal);
    return heal;
  }

  @override
  Future<Map<String, Object>> getAll() async =>
      unreadable ? throw PlatformException(code: 'prefs') : _disk.getAll();

  @override
  Future<bool> clear() async => false;

  @override
  Future<bool> remove(String key) async => false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      false;
}
