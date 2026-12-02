import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../l10n/app_localizations.dart';
import 'recording_title.dart';

String formatDurationHMS(double totalSeconds) {
  final seconds = totalSeconds.round();
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  if (h > 0) return '$h:$mm:$ss';
  return '$mm:$ss';
}

String formatDurationCompact(double totalSeconds) {
  final sec = totalSeconds.round();
  final h = sec ~/ 3600;
  final m = (sec % 3600) ~/ 60;
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}

(int, int) _hoursMinutes(double totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  return (minutes ~/ 60, minutes % 60);
}

String formatHoursMinutes(double totalSeconds) {
  final (h, m) = _hoursMinutes(totalSeconds);
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h $m min';
}

String spokenHoursMinutes(AppLocalizations l10n, double totalSeconds) {
  final (h, m) = _hoursMinutes(totalSeconds);
  if (h == 0) return l10n.format_spokenMinutes(m);
  if (m == 0) return l10n.format_spokenHours(h);
  return l10n.format_spokenHoursAndMinutes(
    l10n.format_spokenHours(h),
    l10n.format_spokenMinutes(m),
  );
}

String formatDurationCompactWithSeconds(Duration d) {
  final secs = d.inSeconds;
  if (secs < 0) return '0s';
  final h = secs ~/ 3600;
  final m = (secs % 3600) ~/ 60;
  final s = secs % 60;
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m ${s}s';
  return '${s}s';
}

String formatRelativeTime(
  BuildContext context,
  DateTime date,
  String localeTag,
) {
  final now = DateTime.now();
  final isSameDay =
      now.year == date.year && now.month == date.month && now.day == date.day;
  if (isSameDay) {
    return MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(date));
  }

  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final isYesterday =
      yesterday.year == date.year &&
      yesterday.month == date.month &&
      yesterday.day == date.day;
  final time = MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay.fromDateTime(date));
  if (isYesterday) {
    final l10n = AppLocalizations.of(context);
    return '${l10n.format_yesterday}, $time';
  }

  final dateFormat = now.year == date.year
      ? intl.DateFormat.MMMd(localeTag)
      : intl.DateFormat.yMMMd(localeTag);
  return '${dateFormat.format(date)}, $time';
}

String formatDurationLong(double totalSeconds) {
  final seconds = totalSeconds.round();
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  if (h > 0) return '${h}h ${m}m ${s}s';
  return '${m}m ${s}s';
}

String formatElapsed(Duration d) {
  final hours = d.inHours.toString().padLeft(2, '0');
  final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

String formatClock(Duration duration) {
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (duration.inHours > 0) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    return '${duration.inHours}:$minutes:$seconds';
  }
  return '${duration.inMinutes}:$seconds';
}

String formatFileSize(int bytes, {String locale = 'en'}) {
  if (bytes < 1024) return '$bytes B';
  final known = intl.Intl.verifiedLocale(
    locale,
    intl.NumberFormat.localeExists,
    onFailure: (_) => 'en',
  );
  final one = intl.NumberFormat('0.0', known);
  if (bytes < 1024 * 1024) return '${one.format(bytes / 1024)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${one.format(bytes / (1024 * 1024))} MB';
  }
  return '${one.format(bytes / (1024 * 1024 * 1024))} GB';
}

String formatDateISO(DateTime? date) {
  if (date == null) return '\u2014';
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String formatDateFull(DateTime date, {String locale = 'en'}) {
  final df = intl.DateFormat.yMMMd(locale);
  final tf = intl.DateFormat.Hm(locale);
  return '${df.format(date)} ${tf.format(date)}';
}

String formatMemberSince(
  DateTime? date,
  AppLocalizations l10n, {
  String locale = 'en',
}) {
  if (date == null) return l10n.format_member;
  final df = intl.DateFormat.yMMM(locale);
  return l10n.format_memberSince(df.format(date));
}

String formatRecordingDate(
  DateTime date,
  String locale, {
  AppLocalizations? l10n,
}) {
  final now = DateTime.now();
  final isToday =
      now.year == date.year && now.month == date.month && now.day == date.day;
  if (isToday && l10n != null) {
    final diff = now.difference(date);
    if (diff.inSeconds < 60) return l10n.format_justNow;
    if (diff.inMinutes < 60) return l10n.format_minutesAgo(diff.inMinutes);
    return l10n.format_hoursAgo(diff.inHours);
  }
  if (isToday) return intl.DateFormat.Hm(locale).format(date);
  if (now.year == date.year) return intl.DateFormat.MMMd(locale).format(date);
  return intl.DateFormat.yMMMd(locale).format(date);
}

/// Clock time, for a recording that never got a title.
///
/// Carries the seconds on purpose: untitled recordings arrive in bursts from
/// the same session, and the fallback has to tell siblings apart.
///
/// `jms`, not `Hms`: the clock convention belongs to the locale, and half the
/// shipped locales do not read a 24-hour clock.
///
/// [date] must already be in local time — it is rendered as handed in. Callers
/// pass `recordedAt` straight off Drift, which stores local, and the sibling
/// [formatRecordingDate] makes the same assumption; converting here and not
/// there would put a shifted clock beside an unshifted date on the same row.
String formatUntitledRecordingTime(DateTime date, String locale) =>
    intl.DateFormat.jms(locale).format(date);

String formatTimeAgo(DateTime time, AppLocalizations l10n) {
  final now = DateTime.now();
  final diff = now.difference(time);

  if (diff.inSeconds < 60) return l10n.format_justNow;
  if (diff.inMinutes < 60) return l10n.format_minutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.format_hoursAgo(diff.inHours);
  if (diff.inDays < 7) return l10n.format_daysAgo(diff.inDays);
  if (diff.inDays < 30) return l10n.format_weeksAgo(diff.inDays ~/ 7);
  return l10n.format_monthsAgo(diff.inDays ~/ 30);
}

String formatDurationMinSec(double totalSeconds) {
  final dur = Duration(milliseconds: (totalSeconds * 1000).round());
  final h = dur.inHours;
  final m = dur.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = dur.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (h > 0) return '${h.toString().padLeft(2, '0')}:$m:$s';
  return '$m:$s';
}

String formatPositionCentis(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  final cs = (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(
    2,
    '0',
  );
  return '$m:$s.$cs';
}

String formatPositionMS(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

String _knownDateLocale(String locale) => intl.Intl.verifiedLocale(
  locale,
  intl.DateFormat.localeExists,
  onFailure: (_) => 'en',
)!;

String formatDayAndMonth(DateTime date, String locale) => recordingDayAndMonth(
  _knownDateLocale(locale),
  date,
).replaceAll(RegExp(r'[,،]?\s*$'), '');

String formatDayAndTime(DateTime date, String locale) {
  final known = _knownDateLocale(locale);
  return '${recordingDayAndMonth(known, date)}'
      '${intl.DateFormat.jm(known).format(date)}';
}

String formatLength(double totalSeconds) {
  final seconds = totalSeconds.round();
  final ss = (seconds % 60).toString().padLeft(2, '0');
  if (seconds < 3600) return '${seconds ~/ 60}:$ss';
  final mm = (seconds % 3600 ~/ 60).toString().padLeft(2, '0');
  return '${seconds ~/ 3600}:$mm:$ss';
}

String formatWhen(
  DateTime date, {
  required DateTime now,
  required String locale,
  required AppLocalizations l10n,
}) {
  final day = DateTime(date.year, date.month, date.day);
  if (day == DateTime(now.year, now.month, now.day)) {
    final ago = now.difference(date);
    if (ago.inMinutes < 1) return l10n.when_now;
    if (ago.inHours < 1) return l10n.when_minutesAgo(ago.inMinutes);
    if (ago.inHours < 6) return l10n.when_hoursAgo(ago.inHours);
    return l10n.when_today;
  }
  if (day == DateTime(now.year, now.month, now.day - 1)) {
    return l10n.when_yesterday;
  }
  return intl.DateFormat.MMMd(locale).format(date);
}

String formatDayMonthYear(DateTime date, String locale) {
  if (const {'zh', 'ko'}.contains(intl.Intl.shortLocale(locale))) {
    return intl.DateFormat.yMMMd(locale).format(date);
  }
  final month = intl.DateFormat.MMM(locale).format(date).replaceAll('.', '');
  return '${date.day} $month ${date.year}';
}
