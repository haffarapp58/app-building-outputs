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

String weekdayShort(DateTime day) => _weekdays[day.weekday - 1];

String weekdayLetter(DateTime day) {
  const List<String> letters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return letters[day.weekday - 1];
}

String monthShort(DateTime day) => _months[day.month - 1];

String fullDate(DateTime day) =>
    '${weekdayShort(day)}, ${monthShort(day)} ${day.day}';

String relativeDate(DateTime day, DateTime today) {
  final DateTime a = DateTime(day.year, day.month, day.day);
  final DateTime b = DateTime(today.year, today.month, today.day);
  final int difference = b.difference(a).inDays;
  if (difference == 0) {
    return 'Today';
  }
  if (difference == 1) {
    return 'Yesterday';
  }
  return fullDate(day);
}
