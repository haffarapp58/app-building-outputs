class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Iterable<String> pastDays = const <String>[],
  }) : _days = {...pastDays};

  final String id;
  final String name;
  final String emoji;

  final Set<String> _days;

  static String keyFor(DateTime day) {
    final DateTime d = DateTime(day.year, day.month, day.day);
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  bool isDone(DateTime day) => _days.contains(keyFor(day));

  void toggle(DateTime day) {
    final String key = keyFor(day);
    if (!_days.remove(key)) {
      _days.add(key);
    }
  }

  int get totalCompletions => _days.length;

  int get currentStreak {
    final DateTime now = DateTime.now();
    DateTime day = DateTime(now.year, now.month, now.day);
    if (!isDone(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
      if (!isDone(day)) {
        return 0;
      }
    }
    int streak = 0;
    while (isDone(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return streak;
  }

  int completedInLast(int count, DateTime reference) {
    int total = 0;
    for (int i = 0; i < count; i++) {
      if (isDone(DateTime(reference.year, reference.month, reference.day - i))) {
        total++;
      }
    }
    return total;
  }
}
