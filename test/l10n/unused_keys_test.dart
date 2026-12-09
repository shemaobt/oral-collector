import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every key in the template is read by some Dart file under lib', () {
    final template =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    final keys = template.keys.where((key) => !key.startsWith('@')).toList();

    final source = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where(
          (file) => !file.uri.pathSegments.last.startsWith('app_localizations'),
        )
        .map((file) => file.readAsStringSync())
        .join('\n');

    final unused =
        keys.where((key) => !RegExp('\\.$key\\b').hasMatch(source)).toList()
          ..sort();

    expect(
      unused,
      isEmpty,
      reason: '${unused.length} key(s) are named by no Dart file: $unused',
    );
  });
}
