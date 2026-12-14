class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  static String dayKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static DateTime _dayOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  bool get isDoneToday => isDoneOn(DateTime.now());

  void toggleOn(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int currentStreak(DateTime now) {
    var cursor = _dayOnly(now);
    if (!isDoneOn(cursor)) {
      cursor = _previousDay(cursor);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = _previousDay(cursor);
    }
    return streak;
  }

  int completionsInLastSevenDays(DateTime now) {
    var count = 0;
    var cursor = _dayOnly(now);
    for (var i = 0; i < 7; i++) {
      if (isDoneOn(cursor)) {
        count++;
      }
      cursor = _previousDay(cursor);
    }
    return count;
  }

  static DateTime _previousDay(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1);
}
