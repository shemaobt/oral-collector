import 'package:intl/intl.dart' as intl;

const _monthWithDayMark = {'zh', 'ko'};

String defaultRecordingTitle({
  String? locale,
  DateTime? now,
  Iterable<String?> existing = const [],
}) {
  final at = now ?? DateTime.now();
  final known = intl.Intl.verifiedLocale(
    locale,
    intl.DateFormat.localeExists,
    onFailure: (_) => 'en',
  );
  final title =
      '${recordingDayAndMonth(known, at)}${_two(at.hour)}:${_two(at.minute)}';
  if (!isTitleTaken(existing, title)) return title;
  return recordingTitleWithSeconds(title, at);
}

String recordingTitleWithSeconds(String title, DateTime at) =>
    '$title:${_two(at.second)}';

bool isAutomaticTitle(String title, String automatic) =>
    title == automatic ||
    RegExp('^${RegExp.escape(automatic)}:[0-9]{2}\$').hasMatch(title);

String _two(int n) => n.toString().padLeft(2, '0');

String recordingDayAndMonth(String? locale, DateTime at) {
  final language = intl.Intl.shortLocale(locale ?? 'en');
  if (_monthWithDayMark.contains(language)) {
    return '${intl.DateFormat.MMMd(locale).format(at)} ';
  }
  final month = intl.DateFormat.MMM(locale).format(at).replaceAll('.', '');
  final comma = language == 'ar' ? '،' : ',';
  return '${at.day} $month$comma ';
}

String resolveRecordingTitle(
  String? input, {
  String? locale,
  DateTime? now,
  Iterable<String?> existing = const [],
}) {
  final trimmed = input?.trim() ?? '';
  if (trimmed.isEmpty) {
    return defaultRecordingTitle(locale: locale, now: now, existing: existing);
  }
  return trimmed;
}

// Raw equality on purpose: the backend deduplicates on the exact stored string,
// so trimming or case-folding here would disagree with the server's 409.
bool isTitleTaken(Iterable<String?> existing, String candidate) =>
    existing.contains(candidate);

String nextNumberedTitle(Iterable<String?> existing, String original) {
  var n = 2;
  while (isTitleTaken(existing, '$original ($n)')) {
    n++;
  }
  return '$original ($n)';
}
