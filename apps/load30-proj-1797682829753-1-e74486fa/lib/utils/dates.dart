const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthNames = [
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

DateTime previousDay(DateTime value) =>
    DateTime(value.year, value.month, value.day - 1);

String formatLongDate(DateTime value) =>
    '${_weekdayNames[value.weekday - 1]}, '
    '${_monthNames[value.month - 1]} ${value.day}';

String weekdayShort(DateTime value) => _weekdayShort[value.weekday - 1];

String dayNumber(DateTime value) => '${value.day}';

String pluralDays(int count) => count == 1 ? '1 day' : '$count days';
