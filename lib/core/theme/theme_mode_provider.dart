import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../platform/blocked_storage.dart';

const _kThemeModeKey = 'app_theme_mode';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_kThemeModeKey);
      state = ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
    } on Object catch (error) {
      if (!isBlockedStorage(error)) rethrow;
      state = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mode == ThemeMode.system) {
        await prefs.remove(_kThemeModeKey);
      } else {
        await prefs.setString(_kThemeModeKey, mode.name);
      }
    } on Object catch (error) {
      if (!isBlockedStorage(error)) rethrow;
    }
  }
}
