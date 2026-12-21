import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorSeed,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorSeed;
  final DateTime createdAt;
  final Set<String> completedDates;

  bool isDone(DateTime day) => completedDates.contains(dateKey(day));

  int streak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var count = 0;
    while (isDone(cursor) && count < 3650) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int completionsInLast(DateTime today, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(addDays(today, -i))) {
        count++;
      }
    }
    return count;
  }

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorSeed,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorSeed: colorSeed ?? this.colorSeed,
      createdAt: createdAt,
      completedDates: completedDates ?? Set<String>.of(this.completedDates),
    );
  }
}
