const _header = [
  'key',
  'english',
  'portuguese',
  'translation',
  'description',
  'correction',
];

String _field(String value) => '"${value.replaceAll('"', '""')}"';

String _line(List<String> fields) => '${fields.map(_field).join(',')}\r\n';

String _description(Map<String, Object?> en, String key) {
  final meta = en['@$key'];
  if (meta is Map<String, Object?>) return '${meta['description'] ?? ''}';
  return '';
}

String buildReviewSheet({
  required Map<String, Object?> startEn,
  required Map<String, Object?> startLocale,
  required Map<String, Object?> nowEn,
  required Map<String, Object?> nowPt,
  required Map<String, Object?> nowLocale,
}) {
  final out = StringBuffer('﻿')..write(_line(_header));
  for (final key in nowEn.keys.where((k) => !k.startsWith('@'))) {
    final touched =
        !startEn.containsKey(key) ||
        startEn[key] != nowEn[key] ||
        startLocale[key] != nowLocale[key];
    if (!touched) continue;
    out.write(
      _line([
        key,
        '${nowEn[key]}',
        '${nowPt[key] ?? ''}',
        '${nowLocale[key] ?? ''}',
        _description(nowEn, key),
        '',
      ]),
    );
  }
  return out.toString();
}
