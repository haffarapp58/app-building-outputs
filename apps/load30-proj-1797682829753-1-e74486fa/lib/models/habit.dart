import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : _completedDays = {...?completedDays};

  final String id;
  String name;
  String emoji;

  final Set<String> _completedDays;

  Set<String> get completedDays => Set.unmodifiable(_completedDays);

  static String dayKey(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  bool isDoneOn(DateTime day) => _completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!_completedDays.add(key)) {
      _completedDays.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = previousDay(cursor);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = previousDay(cursor);
    }
    return streak;
  }

  int weeklyDone(DateTime today) {
    var count = 0;
    var cursor = dateOnly(today);
    for (var i = 0; i < 7; i++) {
      if (isDoneOn(cursor)) count++;
      cursor = previousDay(cursor);
    }
    return count;
  }

  int get totalDone => _completedDays.length;
}
