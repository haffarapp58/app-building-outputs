import 'package:flutter/material.dart';

import '../models/habit.dart';

/// In-memory source of truth for the habit list and today's progress.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => Habit.dayKey(DateTime.now());

  int get totalCount => _habits.length;

  int get doneCount => _habits.where((habit) => isDone(habit)).length;

  double get progress =>
      totalCount == 0 ? 0 : doneCount / totalCount;

  bool isDone(Habit habit) => habit.isCompletedOn(today);

  void toggle(Habit habit) {
    habit.toggle(DateTime.now());
    notifyListeners();
  }

  void addHabit({required String name, required String emoji, required Color color}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    if (_habits.remove(habit)) {
      notifyListeners();
    }
  }

  void _seed() {
    _habits.addAll(<Habit>[
      _seedHabit('Drink water', '💧', const Color(0xFF12B5B0), 6),
      _seedHabit('Read 10 pages', '📖', const Color(0xFFF39C12), 3),
      _seedHabit('Morning run', '🏃', const Color(0xFF2ECC71), 2),
      _seedHabit('Meditate', '🧘', const Color(0xFF6C5CE7), 0),
      _seedHabit('Stretch', '🤸', const Color(0xFFE67E22), 1),
    ]);
  }

  Habit _seedHabit(String name, String emoji, Color color, int streak) {
    final completed = <DateTime>{};
    for (var i = 0; i < streak; i++) {
      completed.add(Habit.dayKey(DateTime.now().subtract(Duration(days: i))));
    }
    return Habit(
      id: name,
      name: name,
      emoji: emoji,
      color: color,
      completedDates: completed,
    );
  }
}
