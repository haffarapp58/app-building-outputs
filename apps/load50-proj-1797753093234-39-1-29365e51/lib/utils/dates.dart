const List<String> weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayNarrowNames = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> weekdayLongNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthLongNames = [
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

const List<String> monthShortNames = [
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

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String weekdayNarrow(int weekday) => weekdayNarrowNames[weekday - 1];

String weekdayShort(int weekday) => weekdayShortNames[weekday - 1];

String weekdayLong(int weekday) => weekdayLongNames[weekday - 1];

String formatLongDate(DateTime date) =>
    '${weekdayLongNames[date.weekday - 1]}, ${monthLongNames[date.month - 1]} ${date.day}';

String formatShortDate(DateTime date) =>
    '${monthShortNames[date.month - 1]} ${date.day}';

String formatMonthDay(DateTime date) =>
    '${monthShortNames[date.month - 1]} ${date.day}';

String scheduleLabel(Set<int> weekdays) {
  if (weekdays.length == 7) return 'Every day';
  if (weekdays.length == 5 && weekdays.containsAll(const {1, 2, 3, 4, 5})) {
    return 'Weekdays';
  }
  if (weekdays.length == 2 && weekdays.containsAll(const {6, 7})) {
    return 'Weekends';
  }
  final ordered = weekdays.toList()..sort();
  return ordered.map(weekdayShort).join(', ');
}

String streakLabel(int days) => days == 1 ? '1-day streak' : '$days-day streak';
