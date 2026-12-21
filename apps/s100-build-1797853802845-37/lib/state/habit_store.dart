import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  static DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  static String dayKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isDone(Habit habit, [DateTime? date]) {
    return habit.completedDays.contains(dayKey(date ?? DateTime.now()));
  }

  void toggle(Habit habit, [DateTime? date]) {
    final key = dayKey(date ?? DateTime.now());
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void setDone(Habit habit, DateTime date, bool done) {
    final key = dayKey(date);
    if (done) {
      habit.completedDays.add(key);
    } else {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  Habit addHabit({required String title, required IconData icon}) {
    final habit = Habit(id: 'h${_nextId++}', title: title.trim(), icon: icon);
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    notifyListeners();
  }

  int completedCount([DateTime? date]) {
    final target = date ?? DateTime.now();
    return _habits.where((habit) => isDone(habit, target)).length;
  }

  double progressFor([DateTime? date]) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(date) / _habits.length;
  }

  bool get allDoneToday => _habits.isNotEmpty && completedCount() == _habits.length;

  int currentStreak(Habit habit, [DateTime? from]) {
    final today = dateOnly(from ?? DateTime.now());
    var cursor = today;
    if (!isDone(habit, today)) {
      cursor = today.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (streak < 3650 && isDone(habit, cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DateTime> recentDays(int count, [DateTime? from]) {
    final today = dateOnly(from ?? DateTime.now());
    return List<DateTime>.generate(
      count,
      (index) => today.subtract(Duration(days: count - 1 - index)),
    );
  }

  double weeklyCompletion([DateTime? from]) {
    if (_habits.isEmpty) {
      return 0;
    }
    final days = recentDays(7, from);
    var done = 0;
    for (final day in days) {
      done += completedCount(day);
    }
    return done / (days.length * _habits.length);
  }

  int perfectDays([DateTime? from]) {
    if (_habits.isEmpty) {
      return 0;
    }
    return recentDays(7, from)
        .where((day) => _habits.every((habit) => isDone(habit, day)))
        .length;
  }

  int get totalCompletions {
    var total = 0;
    for (final habit in _habits) {
      total += habit.totalCompletions;
    }
    return total;
  }

  void _seed() {
    final today = dateOnly(DateTime.now());

    final seeded = <Habit>[
      Habit(id: 'h${_nextId++}', title: 'Drink eight glasses of water', icon: Icons.water_drop_rounded),
      Habit(id: 'h${_nextId++}', title: 'Walk for twenty minutes', icon: Icons.directions_walk_rounded),
      Habit(id: 'h${_nextId++}', title: 'Read ten pages', icon: Icons.menu_book_rounded),
      Habit(id: 'h${_nextId++}', title: 'Stretch and breathe', icon: Icons.self_improvement_rounded),
      Habit(id: 'h${_nextId++}', title: 'Phone away before bed', icon: Icons.bedtime_rounded),
    ];

    final patterns = <List<int>>[
      [1, 2, 3, 4, 5, 6],
      [1, 2, 3, 4, 6],
      [1, 3, 4, 6],
      [1, 2, 5, 6],
      [2, 4, 5],
    ];

    for (var i = 0; i < seeded.length; i++) {
      for (final offset in patterns[i]) {
        seeded[i].completedDays.add(dayKey(today.subtract(Duration(days: offset))));
      }
    }

    seeded[0].completedDays.add(dayKey(today));
    seeded[2].completedDays.add(dayKey(today));

    _habits.addAll(seeded);
  }
}
