// Uso: dart run tool/make_translation_sheets.dart <commit-inicial> <pasta-de-saída>
import 'dart:convert';
import 'dart:io';

import 'translation_review_sheet.dart';

const _locales = ['ar', 'hi', 'id', 'ko', 'sw', 'tpi', 'zh'];

Map<String, Object?> _decode(String json) =>
    jsonDecode(json) as Map<String, Object?>;

Map<String, Object?> _now(String locale) =>
    _decode(File('lib/l10n/app_$locale.arb').readAsStringSync());

Map<String, Object?> _at(String commit, String locale) {
  final shown = Process.runSync('git', [
    'show',
    '$commit:lib/l10n/app_$locale.arb',
  ], stdoutEncoding: utf8);
  if (shown.exitCode != 0) {
    stderr.writeln(shown.stderr);
    exit(1);
  }
  return _decode(shown.stdout as String);
}

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'Uso: dart run tool/make_translation_sheets.dart '
      '<commit-inicial> <pasta-de-saída>',
    );
    exit(64);
  }
  final [commit, outDir] = args;
  Directory(outDir).createSync(recursive: true);
  final nowEn = _now('en');
  final nowPt = _now('pt');
  final startEn = _at(commit, 'en');
  for (final locale in _locales) {
    final sheet = buildReviewSheet(
      startEn: startEn,
      startLocale: _at(commit, locale),
      nowEn: nowEn,
      nowPt: nowPt,
      nowLocale: _now(locale),
    );
    File('$outDir/$locale.csv').writeAsStringSync(sheet);
  }
}
