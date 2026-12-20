const List<String> _weekdaysLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsShort = <String>[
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

String dayKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool isToday(DateTime date) => isSameDay(date, DateTime.now());

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String weekdayLong(DateTime date) => _weekdaysLong[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String monthShort(DateTime date) => _monthsShort[date.month - 1];

String longDate(DateTime date) =>
    '${weekdayLong(date)}, ${monthShort(date)} ${date.day}';

String shortDate(DateTime date) => '${monthShort(date)} ${date.day}';

String relativeDate(DateTime date) {
  final DateTime today = dateOnly(DateTime.now());
  if (isSameDay(date, today)) {
    return 'Today';
  }
  if (isSameDay(date, addDays(today, -1))) {
    return 'Yesterday';
  }
  return longDate(date);
}

String streakLabel(int streak) {
  if (streak <= 0) {
    return 'No streak yet';
  }
  if (streak == 1) {
    return '1 day streak';
  }
  return '$streak day streak';
}
