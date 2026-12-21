const List<String> _weekdays = <String>[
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

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String fullDate(DateTime value) =>
    '${_weekdays[value.weekday - 1]}, ${_months[value.month - 1]} ${value.day}';

String shortWeekday(DateTime value) => _weekdaysShort[value.weekday - 1];

String greetingFor(DateTime value) {
  if (value.hour < 12) {
    return 'Good morning';
  }
  if (value.hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

List<DateTime> lastDays(int count, {DateTime? today}) {
  final DateTime end = dateOnly(today ?? DateTime.now());
  return List<DateTime>.generate(
    count,
    (int index) => addDays(end, index - count + 1),
  );
}
