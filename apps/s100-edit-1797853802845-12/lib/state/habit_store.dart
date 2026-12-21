import 'package:flutter/material.dart';

import '../models/habit.dart';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

class HabitStore extends ChangeNotifier {
  HabitStore._(this._habits, this._completions, this._today);

  factory HabitStore.seeded({DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final habits = <Habit>[
      const Habit(
        id: 'breathe',
        title: 'Take five slow breaths',
        icon: Icons.air_rounded,
      ),
      const Habit(
        id: 'water',
        title: 'Drink a glass of water',
        icon: Icons.water_drop_rounded,
      ),
      const Habit(
        id: 'walk',
        title: 'Take a short walk',
        icon: Icons.directions_walk_rounded,
      ),
      const Habit(
        id: 'pause',
        title: 'Pause for two quiet minutes',
        icon: Icons.self_improvement_rounded,
      ),
      const Habit(
        id: 'journal',
        title: 'Write one calm thought',
        icon: Icons.edit_note_rounded,
      ),
      const Habit(
        id: 'winddown',
        title: 'Wind down by 10',
        icon: Icons.bedtime_rounded,
      ),
    ];

    final completions = <String, Set<String>>{};
    final seedPatterns = <List<String>>[
      <String>['breathe', 'water', 'walk', 'journal'],
      <String>['breathe', 'water', 'pause', 'journal', 'winddown'],
      <String>['water', 'walk', 'journal'],
      <String>['breathe', 'water', 'walk', 'pause', 'journal'],
      <String>['breathe', 'water', 'winddown'],
      <String>['breathe', 'water', 'walk', 'pause', 'journal', 'winddown'],
    ];

    for (var offset = 6; offset >= 1; offset--) {
      final date = today.subtract(Duration(days: offset));
      completions[dayKey(date)] = seedPatterns[6 - offset].toSet();
    }

    return HabitStore._(habits, completions, today);
  }

  final List<Habit> _habits;
  final Map<String, Set<String>> _completions;
  final DateTime _today;
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => _today;

  int get totalHabits => _habits.length;

  int get completedToday => completedOn(_today);

  double get todayRatio => completionFor(_today);

  bool get isTodayComplete =>
      _habits.isNotEmpty && completedOn(_today) == _habits.length;

  bool isCompleted(String habitId, [DateTime? date]) {
    return _completions[dayKey(date ?? _today)]?.contains(habitId) ?? false;
  }

  int completedOn(DateTime date) {
    final done = _completions[dayKey(date)];
    if (done == null || done.isEmpty) return 0;
    return _habits.where((habit) => done.contains(habit.id)).length;
  }

  double completionFor(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedOn(date) / _habits.length;
  }

  void toggle(String habitId) {
    if (!_habits.any((habit) => habit.id == habitId)) return;

    final key = dayKey(_today);
    final done = _completions.putIfAbsent(key, () => <String>{});
    if (!done.add(habitId)) {
      done.remove(habitId);
    }
    if (done.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({required String title, required IconData icon}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      title: title.trim(),
      icon: icon,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required String id,
    required String title,
    required IconData icon,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;

    _habits[index] = _habits[index].copyWith(title: title.trim(), icon: icon);
    notifyListeners();
  }

  void deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits.removeAt(index);

    for (final done in _completions.values) {
      done.remove(id);
    }
    _completions.removeWhere((_, done) => done.isEmpty);
    notifyListeners();
  }

  List<DaySnapshot> lastDays(int count) {
    return List<DaySnapshot>.generate(count, (index) {
      final date = _today.subtract(Duration(days: count - 1 - index));
      return DaySnapshot(
        date: date,
        completed: completedOn(date),
        total: _habits.length,
      );
    });
  }

  double get weeklyRate {
    if (_habits.isEmpty) return 0;
    final snapshots = lastDays(7);
    final completed = snapshots.fold<int>(
      0,
      (sum, snapshot) => sum + snapshot.completed,
    );
    return completed / (_habits.length * snapshots.length);
  }

  int get weeklyCheckIns {
    return lastDays(7)
        .fold<int>(0, (sum, snapshot) => sum + snapshot.completed);
  }

  int get currentStreak {
    var cursor = _today;
    if (completionFor(cursor) < 0.6) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (streak < 365 && completionFor(cursor) >= 0.6) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreakLast30 {
    var best = 0;
    var run = 0;
    for (var offset = 29; offset >= 0; offset--) {
      final date = _today.subtract(Duration(days: offset));
      if (completionFor(date) >= 0.6) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
    }
    return best;
  }

  int weekCountFor(String habitId) {
    var count = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (isCompleted(habitId, _today.subtract(Duration(days: offset)))) {
        count++;
      }
    }
    return count;
  }

  int habitStreak(String habitId) {
    var cursor = _today;
    if (!isCompleted(habitId, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (streak < 365 && isCompleted(habitId, cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
