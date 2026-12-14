import 'package:flutter/material.dart';

import '../models/habit.dart';

/// In-memory store for the user's habits. Nothing is persisted between runs.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    final today = DateTime.now();
    _habits.addAll([
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        icon: '💧',
        color: const Color(0xFF1E88E5),
        completedDates: {dateKey(today)},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read for 20 minutes',
        icon: '📚',
        color: const Color(0xFF8E24AA),
      ),
      Habit(
        id: 'seed-exercise',
        name: 'Exercise for 30 minutes',
        icon: '🏃',
        color: const Color(0xFF43A047),
        completedDates: {dateKey(today)},
      ),
      Habit(
        id: 'seed-meditate',
        name: 'Meditate',
        icon: '🧘',
        color: const Color(0xFFFB8C00),
      ),
    ]);
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int completedCount(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  void addHabit(String name, String icon, Color color) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void toggle(String id, DateTime date) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(date);
        notifyListeners();
        return;
      }
    }
  }
}
