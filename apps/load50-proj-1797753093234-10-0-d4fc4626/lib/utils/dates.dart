const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdaysLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = <String>[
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

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

String dateKey(DateTime value) {
  final DateTime day = dateOnly(value);
  final String year = day.year.toString().padLeft(4, '0');
  final String month = day.month.toString().padLeft(2, '0');
  final String dayPart = day.day.toString().padLeft(2, '0');
  return '$year-$month-$dayPart';
}

String shortWeekday(DateTime value) => _weekdaysShort[value.weekday - 1];

String longWeekday(DateTime value) => _weekdaysLong[value.weekday - 1];

String monthName(int month) => _months[month - 1];

String prettyDate(DateTime value) =>
    '${longWeekday(value)}, ${monthName(value.month)} ${value.day}';

String relativeDateLabel(DateTime value, DateTime today) {
  final int difference = dateOnly(today).difference(dateOnly(value)).inDays;
  if (difference == 0) {
    return 'Today';
  }
  if (difference == 1) {
    return 'Yesterday';
  }
  return prettyDate(value);
}

String streakLabel(int streak) {
  if (streak <= 0) {
    return 'Start today';
  }
  if (streak == 1) {
    return '1 day streak';
  }
  return '$streak day streak';
}
