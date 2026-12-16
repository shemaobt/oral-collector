import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/platform/blocked_storage.dart';

const _kSeenTipsKey = 'screen_tips_seen';

enum TipPlace {
  home('home'),
  recordings('recordings'),
  recording('recording');

  const TipPlace(this.key);

  final String key;
}

final seenTipsProvider = NotifierProvider<SeenTipsNotifier, Set<String>?>(
  SeenTipsNotifier.new,
);

class SeenTipsNotifier extends Notifier<Set<String>?> {
  @override
  Set<String>? build() => null;

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = {...?prefs.getStringList(_kSeenTipsKey)};
    } on Object catch (error) {
      if (!isBlockedStorage(error)) rethrow;
    }
  }

  Future<void> markSeen(TipPlace tip) async {
    final seen = {...?state, tip.key};
    state = seen;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kSeenTipsKey, seen.toList());
    } on Object catch (error) {
      if (!isBlockedStorage(error)) rethrow;
    }
  }

  Future<void> showAgain() async {
    state = {};
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kSeenTipsKey);
    } on Object catch (error) {
      if (!isBlockedStorage(error)) rethrow;
    }
  }
}
