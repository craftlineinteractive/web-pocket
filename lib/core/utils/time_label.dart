import '../constants/app_strings.dart';

/// The single place that formats dates and relative times for the UI.
///
/// Databases and models store UTC timestamps. Screens and widgets call these
/// helpers at the UI edge. [now] is injectable for deterministic tests.

const List<String> _monthLong = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _monthShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _plural(int value, String singular) =>
    value == 1 ? '$value $singular ago' : '$value ${singular}s ago';

/// Relative time label such as "2 hours ago", "Yesterday", "3 days ago",
/// "1 week ago", "2 months ago" or "1 year ago".
String formatTimeLabel(DateTime time, {DateTime? now}) {
  final DateTime reference = (now ?? DateTime.now()).toUtc();
  final DateTime instant = time.toUtc();
  final Duration diff = reference.difference(instant);

  if (diff.isNegative || diff.inMinutes < 1) {
    return SharedStrings.timeJustNow;
  }
  if (diff.inMinutes < 60) {
    return _plural(diff.inMinutes, 'minute');
  }
  if (diff.inHours < 24) {
    return _plural(diff.inHours, 'hour');
  }
  if (diff.inHours < 48) {
    return SharedStrings.timeYesterday;
  }
  if (diff.inDays < 7) {
    return _plural(diff.inDays, 'day');
  }
  if (diff.inDays < 14) {
    return SharedStrings.timeOneWeekAgo;
  }
  if (diff.inDays < 28) {
    return _plural(diff.inDays ~/ 7, 'week');
  }
  if (diff.inDays < 365) {
    final int months = diff.inDays ~/ 30;
    return _plural(months < 1 ? 1 : months, 'month');
  }
  return _plural(diff.inDays ~/ 365, 'year');
}

/// Long date label such as "November 28, 2026" (local time).
String formatDateLabel(DateTime time) {
  final DateTime local = time.toLocal();
  return '${_monthLong[local.month - 1]} ${local.day}, ${local.year}';
}

/// Short date and time label such as "Nov 28, 2026 · 14:22" (local time,
/// 24-hour clock).
String formatDateTimeLabel(DateTime time) {
  final DateTime local = time.toLocal();
  final String hour = local.hour.toString().padLeft(2, '0');
  final String minute = local.minute.toString().padLeft(2, '0');
  return '${_monthShort[local.month - 1]} ${local.day}, ${local.year}'
      '${CollectionDetailsStrings.dateTimeSeparator}$hour:$minute';
}
