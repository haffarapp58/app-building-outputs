import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;
  int get totalHabits => _habits.length;

  int get completedToday => _habits.where((h) => h.isCompletedOn(DateTime.now())).length;

  double get todayProgress {
    if (_habits.isEmpty) return 0;
    return completedToday / _habits.length;
  }

  int get bestCurrentStreak {
    if (_habits.isEmpty) return 0;
    return _habits.map(currentStreak).reduce((a, b) => a > b ? a : b);
  }

  void toggleToday(Habit habit) {
    final key = dayKey(DateTime.now());
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.colorValue = colorValue;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var day = dateOnly(DateTime.now());
    if (!habit.isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.isCompletedOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completedDays.isEmpty) return 0;
    final days = habit.completedDays
        .map(parseDayKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final diff = days[i].difference(days[i - 1]).inDays;
      if (diff == 1) {
        run++;
        if (run > best) best = run;
      } else if (diff > 1) {
        run = 1;
      }
    }
    return best;
  }

  int completedInLastDays(Habit habit, int count) {
    final today = dateOnly(DateTime.now());
    var total = 0;
    for (var i = 0; i < count; i++) {
      if (habit.isCompletedOn(today.subtract(Duration(days: i)))) total++;
    }
    return total;
  }

  int completedOn(DateTime day) => _habits.where((h) => h.isCompletedOn(day)).length;

  double progressOn(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedOn(day) / _habits.length;
  }

  List<Habit> get rankedByStreak {
    final sorted = List<Habit>.of(_habits);
    sorted.sort((a, b) => currentStreak(b).compareTo(currentStreak(a)));
    return sorted;
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    final names = <String>['Drink water', 'Ten minute walk', 'Read a page', 'Deep breaths'];
    final emojis = <String>['💧', '🚶', '📖', '🌿'];
    final colors = <int>[0xFF2563EB, 0xFF0D9488, 0xFF7C3AED, 0xFFDB2777];
    final offsets = <List<int>>[
      <int>[1, 2, 3, 4, 5, 6, 8, 9, 10],
      <int>[1, 2, 4, 5, 7, 9],
      <int>[1, 3, 4, 6, 8],
      <int>[0, 2, 3, 5, 6],
    ];

    for (var i = 0; i < names.length; i++) {
      final completed = <String>{};
      for (final offset in offsets[i]) {
        completed.add(dayKey(today.subtract(Duration(days: offset))));
      }
      _habits.add(
        Habit(
          id: 'habit-${_nextId++}',
          name: names[i],
          emoji: emojis[i],
          colorValue: colors[i],
          completedDays: completed,
        ),
      );
    }
  }
}
