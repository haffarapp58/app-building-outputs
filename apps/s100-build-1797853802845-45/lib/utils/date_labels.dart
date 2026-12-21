const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _shortWeekdayNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthNames = <String>[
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

String longDateLabel(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} ${date.day}';

String shortWeekdayLabel(DateTime date) =>
    _shortWeekdayNames[date.weekday - 1];

String greetingForHour(int hour) {
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String pluralize(int count, String singular, [String? plural]) {
  if (count == 1) {
    return '$count $singular';
  }
  return '$count ${plural ?? '${singular}s'}';
}
