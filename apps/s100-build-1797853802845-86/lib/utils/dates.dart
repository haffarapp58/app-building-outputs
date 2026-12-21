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

String dayKey(DateTime day) {
  final y = day.year.toString().padLeft(4, '0');
  final m = day.month.toString().padLeft(2, '0');
  final d = day.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

DateTime? parseDayKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

String formatLongDate(DateTime day) {
  final weekday = _weekdays[(day.weekday - 1) % 7];
  final month = _months[(day.month - 1) % 12];
  return '$weekday, $month ${day.day}';
}

String weekdayInitial(DateTime day) {
  const initials = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return initials[(day.weekday - 1) % 7];
}
