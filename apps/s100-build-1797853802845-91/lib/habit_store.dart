import 'package:flutter/foundation.dart';

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tint,
  });

  final int id;
  final String name;
  final String emoji;
  final int tint;
}

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get rate => total == 0 ? 0 : completed / total;

  bool get isPerfect => total > 0 && completed >= total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({bool seedDefaults = true}) {
    if (seedDefaults) {
      _addDefaults();
    }
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<int>> _completed = <String, Set<int>>{};
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static DateTime _addDays(DateTime day, int days) {
    return DateTime(day.year, day.month, day.day + days);
  }

  String _key(DateTime day) {
    final date = dateOnly(day);
    final month = date.month.toString().padLeft(2, '0');
    final dayOfMonth = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$dayOfMonth';
  }

  bool isCompleted(DateTime day, int habitId) {
    return _completed[_key(day)]?.contains(habitId) ?? false;
  }

  int completedCountForDay(DateTime day) {
    final done = _completed[_key(day)];
    if (done == null) {
      return 0;
    }
    final activeIds = _habits.map((habit) => habit.id).toSet();
    return done.where(activeIds.contains).length;
  }

  double progressForDay(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCountForDay(day) / _habits.length;
  }

  void toggleHabit(DateTime day, int habitId) {
    if (!_habits.any((habit) => habit.id == habitId)) {
      return;
    }
    final key = _key(day);
    final done = _completed.putIfAbsent(key, () => <int>{});
    if (!done.remove(habitId)) {
      done.add(habitId);
    }
    if (done.isEmpty) {
      _completed.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    int? tint,
  }) {
    final habit = Habit(
      id: _nextId++,
      name: name.trim(),
      emoji: emoji,
      tint: tint ?? _habits.length % 5,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(int habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    for (final done in _completed.values) {
      done.remove(habitId);
    }
    _completed.removeWhere((key, done) => done.isEmpty);
    notifyListeners();
  }

  int streakFor(int habitId, {DateTime? today}) {
    var day = dateOnly(today ?? DateTime.now());
    if (!isCompleted(day, habitId)) {
      day = _addDays(day, -1);
    }
    var streak = 0;
    while (isCompleted(day, habitId)) {
      streak += 1;
      day = _addDays(day, -1);
      if (streak > 3650) {
        break;
      }
    }
    return streak;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit.id);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  Habit? get mostConsistentHabit {
    Habit? result;
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit.id);
      if (streak > best) {
        best = streak;
        result = habit;
      }
    }
    return result;
  }

  List<DaySummary> recentDays({int count = 7, DateTime? today}) {
    final end = dateOnly(today ?? DateTime.now());
    return List<DaySummary>.generate(count, (index) {
      final day = _addDays(end, -(count - 1 - index));
      return DaySummary(
        date: day,
        completed: completedCountForDay(day),
        total: _habits.length,
      );
    });
  }

  int get perfectDaysThisWeek {
    return recentDays().where((day) => day.isPerfect).length;
  }

  int get completedThisWeek {
    return recentDays().fold<int>(
      0,
      (total, day) => total + day.completed,
    );
  }

  double get weeklyCompletionRate {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedThisWeek / (_habits.length * 7);
  }

  void _addDefaults() {
    addHabit(name: 'Take five slow breaths', emoji: '🌬️', tint: 0);
    addHabit(name: 'Drink a glass of water', emoji: '💧', tint: 1);
    addHabit(name: 'Step outside for ten minutes', emoji: '🌿', tint: 2);
    addHabit(name: 'Write down one good thing', emoji: '✍️', tint: 3);
    addHabit(name: 'Stretch for two minutes', emoji: '🧘', tint: 4);
  }
}
