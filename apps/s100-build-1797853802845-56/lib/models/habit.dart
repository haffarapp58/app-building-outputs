String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  bool toggle(DateTime date) {
    final key = dateKey(date);
    if (completedDates.remove(key)) {
      return false;
    }
    completedDates.add(key);
    return true;
  }

  int currentStreak(DateTime today) {
    var day = dateOnly(today);
    if (!isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
      if (!isCompletedOn(day)) {
        return 0;
      }
    }

    var streak = 0;
    while (isCompletedOn(day)) {
      streak += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double completionRate(Iterable<DateTime> days) {
    final list = days.toList();
    if (list.isEmpty) {
      return 0;
    }
    final completed = list.where(isCompletedOn).length;
    return completed / list.length;
  }
}
