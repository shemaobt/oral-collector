import 'package:flutter_test/flutter_test.dart';

import '../../tool/translation_review_sheet.dart';

typedef _Rows = List<List<String>>;

String _sheet({
  Map<String, Object?> startEn = const {},
  Map<String, Object?> startLocale = const {},
  Map<String, Object?> nowEn = const {},
  Map<String, Object?> nowPt = const {},
  Map<String, Object?> nowLocale = const {},
}) => buildReviewSheet(
  startEn: startEn,
  startLocale: startLocale,
  nowEn: nowEn,
  nowPt: nowPt,
  nowLocale: nowLocale,
);

_Rows _parse(String csv) {
  expect(csv.startsWith('﻿'), isTrue);
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  final text = csv.substring(1);
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"' && i + 1 < text.length && text[i + 1] == '"') {
        field.write('"');
        i++;
      } else if (c == '"') {
        quoted = false;
      } else {
        field.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(field.toString());
      field.clear();
    } else if (c == '\r') {
      continue;
    } else if (c == '\n') {
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
    } else {
      field.write(c);
    }
  }
  return rows;
}

void main() {
  const start = {'kept': 'Kept', 'edited': 'Old', 'retranslated': 'Same'};
  const startLocale = {'kept': 'k', 'edited': 'e', 'retranslated': 'old-t'};

  test('lists new, English-changed and translation-changed keys only', () {
    final rows = _parse(
      _sheet(
        startEn: start,
        startLocale: startLocale,
        nowEn: {
          'kept': 'Kept',
          'edited': 'New',
          'retranslated': 'Same',
          'fresh': 'Fresh',
        },
        nowLocale: {
          'kept': 'k',
          'edited': 'e',
          'retranslated': 'new-t',
          'fresh': 'f',
        },
      ),
    );
    expect(rows.skip(1).map((r) => r.first), [
      'edited',
      'retranslated',
      'fresh',
    ]);
  });

  test('a key removed since the start is not listed', () {
    final rows = _parse(
      _sheet(startEn: {'gone': 'Gone'}, startLocale: {'gone': 'g'}, nowEn: {}),
    );
    expect(rows.length, 1);
  });

  test('each line carries key, English, Portuguese, translation, '
      'description and an empty correction', () {
    final rows = _parse(
      _sheet(
        nowEn: {
          'fresh': 'Fresh',
          '@fresh': {'description': 'Shown on a new thing'},
        },
        nowPt: {'fresh': 'Novo'},
        nowLocale: {'fresh': 'جديد'},
      ),
    );
    expect(rows.first, [
      'key',
      'english',
      'portuguese',
      'translation',
      'description',
      'correction',
    ]);
    expect(rows[1], [
      'fresh',
      'Fresh',
      'Novo',
      'جديد',
      'Shown on a new thing',
      '',
    ]);
  });

  test('a key without a description gets an empty description', () {
    final rows = _parse(
      _sheet(
        nowEn: {'fresh': 'Fresh'},
        nowPt: {'fresh': 'Novo'},
        nowLocale: {'fresh': 'x'},
      ),
    );
    expect(rows[1][4], '');
  });

  test('commas, quotes, line breaks and placeholders survive quoting', () {
    const tricky = 'Say "hi", {count}\nsecond line';
    final rows = _parse(
      _sheet(
        nowEn: {'fresh': tricky},
        nowPt: {'fresh': tricky},
        nowLocale: {'fresh': tricky},
      ),
    );
    expect(rows[1].sublist(1, 4), [tricky, tricky, tricky]);
  });

  test('@key metadata entries are not listed as phrases', () {
    final rows = _parse(
      _sheet(
        nowEn: {
          'fresh': 'Fresh',
          '@fresh': {'description': 'd'},
        },
        nowPt: {'fresh': 'Novo'},
        nowLocale: {'fresh': 'x'},
      ),
    );
    expect(rows.skip(1).map((r) => r.first), ['fresh']);
  });
}
