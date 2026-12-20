const weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const weekdayLetters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const monthNames = <String>[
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
  return '${weekdayNames[date.weekday - 1]}, '
      '${monthNames[date.month - 1]} ${date.day}';
}

String formatShortDate(DateTime date) {
  final month = monthNames[date.month - 1];
  return '${month.substring(0, 3)} ${date.day}';
}

String weekdayName(int weekday) => weekdayNames[weekday - 1];

String weekdayLetter(int weekday) => weekdayLetters[weekday - 1];

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
