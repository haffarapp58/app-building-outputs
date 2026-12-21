const List<String> _weekdays = <String>[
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

String formatFullDate(DateTime date) {
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}

String weekdayInitial(DateTime date) {
  return _weekdays[date.weekday - 1].substring(0, 1);
}

String weekdayLong(DateTime date) {
  return _weekdays[date.weekday - 1];
}

String shortMonthDay(DateTime date) {
  return '${_months[date.month - 1].substring(0, 3)} ${date.day}';
}
