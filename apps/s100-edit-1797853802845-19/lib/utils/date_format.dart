const _weekdaysLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const _monthsShort = <String>[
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

String longDate(DateTime date) {
  return '${_weekdaysLong[date.weekday - 1]}, '
      '${_monthsShort[date.month - 1]} ${date.day}';
}

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String shortDate(DateTime date) {
  return '${_monthsShort[date.month - 1]} ${date.day}';
}
