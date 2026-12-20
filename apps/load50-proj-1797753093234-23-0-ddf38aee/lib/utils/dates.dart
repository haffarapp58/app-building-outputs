const List<String> _weekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _months = <String>[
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

const List<String> _weekdaysLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dateKey(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

String weekdayShort(DateTime value) => _weekdays[value.weekday - 1];

String weekdayLong(DateTime value) => _weekdaysLong[value.weekday - 1];

String monthShort(DateTime value) => _months[value.month - 1];

String friendlyDate(DateTime value) {
  final today = dateOnly(DateTime.now());
  if (isSameDay(value, today)) {
    return 'Today';
  }
  if (isSameDay(value, addDays(today, -1))) {
    return 'Yesterday';
  }
  return '${weekdayLong(value)}, ${monthShort(value)} ${value.day}';
}

String longDate(DateTime value) =>
    '${weekdayLong(value)}, ${monthShort(value)} ${value.day}';

String shortDate(DateTime value) =>
    '${weekdayShort(value)} ${monthShort(value)} ${value.day}';
