const List<String> weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> monthShort = <String>[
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

/// Returns a calendar day with the time of day removed.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Adds calendar days without relying on fixed 24 hour durations.
DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

/// Stable key for a calendar day, used to store check-ins.
String dayKey(DateTime value) {
  final DateTime day = dateOnly(value);
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-$month-$date';
}

String prettyDate(DateTime value) {
  final DateTime day = dateOnly(value);
  return '${weekdayShort[day.weekday - 1]}, ${monthShort[day.month - 1]} ${day.day}';
}
