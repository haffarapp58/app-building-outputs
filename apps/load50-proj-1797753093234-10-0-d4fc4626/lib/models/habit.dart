import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  String name;
  String emoji;
  final DateTime createdAt;
  final Set<String> completions;

  bool isDone(DateTime date) => completions.contains(dateKey(date));

  int get totalCompletions => completions.length;

  int currentStreak([DateTime? reference]) {
    final DateTime today = dateOnly(reference ?? DateTime.now());
    DateTime cursor = today;
    if (!isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    int streak = 0;
    while (isDone(cursor)) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }
}
