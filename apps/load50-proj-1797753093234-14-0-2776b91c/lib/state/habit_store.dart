import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => Habit.dayOf(DateTime.now());

  int get doneToday => _habits.where((habit) => habit.isDone(today)).length;

  int get totalHabits => _habits.length;

  double get progress =>
      totalHabits == 0 ? 0 : doneToday / totalHabits.toDouble();

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.completions.length);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streak(today);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  int get completionsThisWeek {
    var count = 0;
    for (final habit in _habits) {
      count += habit.completionsInLastDays(today, 7);
    }
    return count;
  }

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.doneOn(day)).length;

  double ratioOn(DateTime day) =>
      totalHabits == 0 ? 0 : completedOn(day) / totalHabits.toDouble();

  List<DateTime> get lastSevenDays {
    final base = today;
    return List<DateTime>.generate(
      7,
      (index) => DateTime(base.year, base.month, base.day - (6 - index)),
    );
  }

  void toggle(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _nextId += 1;
    _habits.add(
      Habit(
        id: 'habit-$_nextId-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  int removeHabit(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    final target = index.clamp(0, _habits.length);
    _habits.insert(target, habit);
    notifyListeners();
  }

  void _seed() {
    final base = today;
    final water = Habit(
      id: 'habit-seed-water',
      name: 'Drink water',
      emoji: '💧',
      color: const Color(0xFF3E8EDE),
    );
    final move = Habit(
      id: 'habit-seed-move',
      name: 'Move for 20 minutes',
      emoji: '🏃',
      color: const Color(0xFFE07A3F),
    );
    final read = Habit(
      id: 'habit-seed-read',
      name: 'Read 10 pages',
      emoji: '📖',
      color: const Color(0xFF8B6FD6),
    );
    final tidy = Habit(
      id: 'habit-seed-tidy',
      name: 'Tidy up for 5 minutes',
      emoji: '🧹',
      color: const Color(0xFF3FA37C),
    );

    void mark(Habit habit, List<int> daysAgo) {
      for (final offset in daysAgo) {
        habit.completions.add(
          DateTime(base.year, base.month, base.day - offset),
        );
      }
    }

    mark(water, [1, 2, 3, 4, 6]);
    mark(move, [1, 2, 4, 6]);
    mark(read, [0, 1, 3, 5]);
    mark(tidy, [2, 6]);

    _habits.addAll([water, move, read, tidy]);
  }
}
