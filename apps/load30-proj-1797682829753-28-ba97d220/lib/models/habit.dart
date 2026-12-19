import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Iterable<DateTime> completedDates = const <DateTime>[],
  }) : _completedDays = <String>{
          for (final DateTime date in completedDates) dayKey(date),
        };

  final String id;
  String name;
  String emoji;
  final Set<String> _completedDays;

  int get totalCheckIns => _completedDays.length;

  bool isCompletedOn(DateTime day) => _completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final String key = dayKey(day);
    if (!_completedDays.remove(key)) {
      _completedDays.add(key);
    }
  }

  int completionsInLastDays(DateTime today, int days) {
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      if (isCompletedOn(addDays(today, -offset))) {
        count++;
      }
    }
    return count;
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }
}
