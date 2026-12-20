import '../utils/date_labels.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  final int colorValue;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));

  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (completedDays.remove(key)) {
      return false;
    }
    completedDays.add(key);
    return true;
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completionsInLast(DateTime today, int days) {
    return lastNDays(today, days).where(isCompletedOn).length;
  }
}
