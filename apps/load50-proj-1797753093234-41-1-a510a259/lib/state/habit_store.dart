import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => isCompleted(habit, DateTime.now())).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get totalCheckIns =>
      _completions.values.fold(0, (sum, entries) => sum + entries.length);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  double get weeklyRate {
    final days = recentDays(7);
    final total = days.fold(0, (sum, day) => sum + day.total);
    final completed = days.fold(0, (sum, day) => sum + day.completed);
    return total == 0 ? 0 : completed / total;
  }

  bool isCompleted(Habit habit, DateTime day) {
    return _completions[_key(day)]?.contains(habit.id) ?? false;
  }

  int currentStreak(Habit habit) {
    var cursor = _dateOnly(DateTime.now());
    if (!isCompleted(habit, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompleted(habit, cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DayProgress> recentDays(int count) {
    final today = _dateOnly(DateTime.now());
    return List.generate(count, (index) {
      final day = today.subtract(Duration(days: count - 1 - index));
      final completed =
          _habits.where((habit) => isCompleted(habit, day)).length;
      return DayProgress(day: day, completed: completed, total: _habits.length);
    });
  }

  void toggleToday(Habit habit) {
    final day = _dateOnly(DateTime.now());
    final key = _key(day);
    final entries = _completions.putIfAbsent(key, () => <String>{});
    if (entries.contains(habit.id)) {
      entries.remove(habit.id);
      if (entries.isEmpty) {
        _completions.remove(key);
      }
    } else {
      entries.add(habit.id);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      icon: icon,
      color: color,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required Habit habit,
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit.copyWith(name: name, icon: icon, color: color);
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    for (final entries in _completions.values) {
      entries.remove(habit.id);
    }
    _completions.removeWhere((key, entries) => entries.isEmpty);
    notifyListeners();
  }

  void _seed() {
    final today = _dateOnly(DateTime.now());
    _habits.addAll([
      Habit(
        id: 'morning-stretch',
        name: 'Morning stretch',
        icon: Icons.self_improvement_rounded,
        color: const Color(0xFF00695C),
        createdAt: today.subtract(const Duration(days: 18)),
      ),
      Habit(
        id: 'read-ten-pages',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF1565C0),
        createdAt: today.subtract(const Duration(days: 14)),
      ),
      Habit(
        id: 'drink-water',
        name: 'Drink more water',
        icon: Icons.water_drop_rounded,
        color: const Color(0xFFB25E00),
        createdAt: today.subtract(const Duration(days: 9)),
      ),
    ]);

    for (var offset = 1; offset <= 6; offset += 1) {
      final day = today.subtract(Duration(days: offset));
      for (var index = 0; index < _habits.length; index += 1) {
        if ((offset + index) % 4 != 0) {
          _completions
              .putIfAbsent(_key(day), () => <String>{})
              .add(_habits[index].id);
        }
      }
    }

    _completions
        .putIfAbsent(_key(today), () => <String>{})
        .add(_habits.first.id);
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  String _key(DateTime value) {
    final day = _dateOnly(value);
    return '${day.year}-${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
  }
}
