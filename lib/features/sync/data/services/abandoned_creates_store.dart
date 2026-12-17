import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef AbandonedCreate = ({
  String localId,
  String? serverId,
  Map<String, dynamic>? body,
  String? userId,
  DateTime at,
});

class AbandonedCreatesStore {
  static const _key = 'com.shema.oralCollector.abandoned_server_creates';

  Future<List<AbandonedCreate>> all() async {
    final prefs = await SharedPreferences.getInstance();
    final held = prefs.getString(_key);
    if (held == null) return const [];
    return [
      for (final entry in (jsonDecode(held) as Map<String, dynamic>).entries)
        (
          localId: entry.key,
          serverId: entry.value['serverId'] as String?,
          body: entry.value['body'] as Map<String, dynamic>?,
          userId: entry.value['userId'] as String?,
          at: DateTime.parse(entry.value['at'] as String),
        ),
    ];
  }

  Future<void> add(AbandonedCreate create) => _write(
    (held) => held[create.localId] = {
      'serverId': create.serverId,
      'body': create.body,
      'userId': create.userId,
      'at': create.at.toIso8601String(),
    },
  );

  Future<void> remove(String localId) => _write((held) => held.remove(localId));

  Future<void> _write(void Function(Map<String, dynamic> held) change) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    final held = raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    change(held);
    await prefs.setString(_key, jsonEncode(held));
  }
}
