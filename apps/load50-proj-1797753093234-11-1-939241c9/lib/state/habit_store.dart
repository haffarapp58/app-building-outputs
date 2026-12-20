import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get total => _habits.length;

  int completedCount(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  double completionFor(DateTime date) =>
      _habits.isEmpty ? 0 : completedCount(date) / _habits.length;

  void toggle(Habit habit, DateTime date) {
    final key = dateKey(date);
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  void addHabit(String name, IconData icon) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        icon: icon,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  int streak(Habit habit, DateTime from) {
    var day = DateTime(from.year, from.month, from.day);
    if (!habit.isCompletedOn(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (habit.isCompletedOn(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  double weeklyCompletion(DateTime today) {
    if (_habits.isEmpty) return 0;
    var done = 0;
    for (var i = 0; i < 7; i++) {
      done += completedCount(DateTime(today.year, today.month, today.day - i));
    }
    return done / (_habits.length * 7);
  }

  void _seed() {
    final today = DateTime.now();

    Habit build(String id, String name, IconData icon, int streak) {
      final set = <String>{};
      for (var i = 0; i < streak; i++) {
        set.add(dateKey(DateTime(today.year, today.month, today.day - i)));
      }
      return Habit(id: id, name: name, icon: icon, completedDates: set);
    }

    _habits.addAll(<Habit>[
      build('seed-1', 'Drink water', Icons.water_drop_outlined, 4),
      build('seed-2', 'Read 10 pages', Icons.menu_book_outlined, 2),
      build('seed-3', 'Walk 20 minutes', Icons.directions_walk_outlined, 7),
      build('seed-4', 'Meditate', Icons.self_improvement_outlined, 0),
    ]);
  }
}
