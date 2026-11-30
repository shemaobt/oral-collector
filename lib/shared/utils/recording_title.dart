import 'package:intl/intl.dart' as intl;

String defaultRecordingTitle({
  String? locale,
  DateTime? now,
  Iterable<String?> existing = const [],
}) {
  final at = now ?? DateTime.now();
  final month = intl.DateFormat.MMM(locale).format(at).replaceAll('.', '');
  final time = intl.DateFormat.Hm(locale).format(at);
  final title = '${at.day} $month, $time';
  if (!isTitleTaken(existing, title)) return title;
  return '$title:${at.second.toString().padLeft(2, '0')}';
}

String resolveRecordingTitle(
  String? input, {
  String? locale,
  Iterable<String?> existing = const [],
}) {
  final trimmed = input?.trim() ?? '';
  if (trimmed.isEmpty) {
    return defaultRecordingTitle(locale: locale, existing: existing);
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
