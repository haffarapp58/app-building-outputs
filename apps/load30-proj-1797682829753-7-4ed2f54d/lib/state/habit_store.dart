import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed(DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  bool get isEmpty => _habits.isEmpty;

  int doneCount(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double progress(DateTime day) {
    if (_habits.isEmpty) return 0;
    return doneCount(day) / _habits.length;
  }

  int bestStreak(DateTime today) {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  void toggleDone(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required IconData icon,
    required Color color,
  }) {
    habit
      ..name = name.trim()
      ..icon = icon
      ..color = color;
    notifyListeners();
  }

  int indexOf(Habit habit) => _habits.indexOf(habit);

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed(DateTime now) {
    final today = DateUtils.dateOnly(now);
    DateTime daysAgo(int days) => today.subtract(Duration(days: days));

    final water = Habit(
      id: 'seed-water',
      name: 'Drink water',
      icon: Icons.water_drop_rounded,
      color: habitColorChoices[0],
    );
    for (final day in [0, 1, 2, 3, 4, 5]) {
      water.setDone(daysAgo(day), true);
    }

    final read = Habit(
      id: 'seed-read',
      name: 'Read 10 pages',
      icon: Icons.menu_book_rounded,
      color: habitColorChoices[1],
    );
    for (final day in [0, 1, 3, 4]) {
      read.setDone(daysAgo(day), true);
    }

    final move = Habit(
      id: 'seed-move',
      name: 'Move your body',
      icon: Icons.directions_run_rounded,
      color: habitColorChoices[2],
    );
    for (final day in [1, 2, 4, 6]) {
      move.setDone(daysAgo(day), true);
    }

    final meditate = Habit(
      id: 'seed-meditate',
      name: 'Meditate for 5 minutes',
      icon: Icons.self_improvement_rounded,
      color: habitColorChoices[3],
    );
    for (final day in [0, 2, 3]) {
      meditate.setDone(daysAgo(day), true);
    }

    _habits.addAll(<Habit>[water, read, move, meditate]);
  }
}
