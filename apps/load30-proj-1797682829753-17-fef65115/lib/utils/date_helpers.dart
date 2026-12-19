DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

DateTime startOfWeek(DateTime value) {
  final day = dateOnly(value);
  return addDays(day, -(day.weekday - DateTime.monday));
}

bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dateKey(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> monthNames = [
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

String formatLongDate(DateTime value) =>
    '${weekdayNames[value.weekday - 1]}, ${monthNames[value.month - 1]} ${value.day}';

String formatWeekRange(DateTime weekStart) {
  final start = dateOnly(weekStart);
  final end = addDays(start, 6);
  if (start.month == end.month && start.year == end.year) {
    return '${monthShortNames[start.month - 1]} ${start.day} – ${end.day}';
  }
  if (start.year == end.year) {
    return '${monthShortNames[start.month - 1]} ${start.day} – ${monthShortNames[end.month - 1]} ${end.day}';
  }
  return '${monthShortNames[start.month - 1]} ${start.day}, ${start.year} – ${monthShortNames[end.month - 1]} ${end.day}, ${end.year}';
}

String weekOffsetLabel(int offset) {
  if (offset == 0) return 'This week';
  if (offset == -1) return 'Last week';
  return '${-offset} weeks ago';
}

String formatDayProgress(int completed, int scheduled) =>
    '$completed/$scheduled';
