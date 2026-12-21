String _two(int value) => value.toString().padLeft(2, '0');

String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _shortWeekdayNames = [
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

String weekdayName(int weekday) => _weekdayNames[(weekday - 1) % 7];

String shortWeekday(DateTime date) => _shortWeekdayNames[date.weekday - 1];

String monthName(int month) => _monthNames[(month - 1) % 12];

String longDate(DateTime date) =>
    '${weekdayName(date.weekday)}, ${monthName(date.month)} ${date.day}';
