import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTracker extends ChangeNotifier {
  HabitTracker.seeded() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int completedToday([DateTime? now]) {
    final today = now ?? DateTime.now();
    return _habits.where((habit) => habit.isCompletedOn(today)).length;
  }

  double todayProgress([DateTime? now]) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday(now) / _habits.length;
  }

  void toggleToday(String id) {
    final habit = _habitById(id);
    if (habit == null) {
      return;
    }
    habit.toggleOn(DateTime.now());
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = Habit(
      id: _newId(),
      name: name.trim(),
      emoji: emoji,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, {int? index}) {
    if (_habits.any((existing) => existing.id == habit.id)) {
      return;
    }
    var target = index ?? _habits.length;
    if (target < 0) {
      target = 0;
    }
    if (target > _habits.length) {
      target = _habits.length;
    }
    _habits.insert(target, habit);
    notifyListeners();
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  String _newId() {
    _nextId++;
    return 'habit-$_nextId';
  }

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    void seed(
      String name,
      String emoji,
      Color color,
      List<int> daysAgo,
    ) {
      final habit = Habit(
        id: _newId(),
        name: name,
        emoji: emoji,
        color: color,
        completedDays: {
          for (final offset in daysAgo)
            habitDateKey(DateTime(today.year, today.month, today.day - offset)),
        },
      );
      _habits.add(habit);
    }

    seed('Drink water', '💧', const Color(0xFF2E9E9E), [0, 1, 2, 3, 4]);
    seed('Read 10 pages', '📚', const Color(0xFF6C63FF), [1, 2, 3]);
    seed('Morning walk', '🚶', const Color(0xFFF09A3E), []);
    seed('Meditate', '🧘', const Color(0xFFB06AB3), [0]);
  }
}
