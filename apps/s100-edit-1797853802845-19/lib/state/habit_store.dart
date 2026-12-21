import 'package:flutter/material.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => _day(DateTime.now());

  int get completedTodayCount => completedCountForDay(today);

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedTodayCount / _habits.length;
  }

  bool get isTodayComplete =>
      _habits.isNotEmpty && completedTodayCount == _habits.length;

  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isCompleted(Habit habit, {DateTime? date}) {
    final key = dateKey(date ?? DateTime.now());
    return _completions[key]?.contains(habit.id) ?? false;
  }

  int completedCountForDay(DateTime date) {
    final completed = _completions[dateKey(date)];
    if (completed == null) {
      return 0;
    }
    return _habits.where((habit) => completed.contains(habit.id)).length;
  }

  void toggle(Habit habit) {
    final key = dateKey(DateTime.now());
    final completed = _completions.putIfAbsent(key, () => <String>{});
    if (!completed.remove(habit.id)) {
      completed.add(habit.id);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required int colorValue,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        icon: icon,
        colorValue: colorValue,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    for (final completed in _completions.values) {
      completed.remove(id);
    }
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var day = today;
    if (!isCompleted(habit, date: day)) {
      day = day.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (isCompleted(habit, date: day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DayProgress> lastSevenDays() {
    final days = <DayProgress>[];
    final end = today;
    for (var offset = 6; offset >= 0; offset--) {
      final date = end.subtract(Duration(days: offset));
      days.add(
        DayProgress(
          date: date,
          completed: completedCountForDay(date),
          total: _habits.length,
        ),
      );
    }
    return days;
  }

  int get checksThisWeek {
    final days = lastSevenDays();
    return days.fold(0, (total, day) => total + day.completed);
  }

  int get perfectDaysThisWeek {
    return lastSevenDays()
        .where((day) => day.total > 0 && day.completed == day.total)
        .length;
  }

  double get weekCompletionRate {
    if (_habits.isEmpty) {
      return 0;
    }
    final possible = _habits.length * 7;
    return checksThisWeek / possible;
  }

  double completionRateForHabit(Habit habit) {
    var completed = 0;
    final end = today;
    for (var offset = 0; offset < 7; offset++) {
      if (isCompleted(habit, date: end.subtract(Duration(days: offset)))) {
        completed++;
      }
    }
    return completed / 7;
  }

  void refresh() {
    notifyListeners();
  }

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  void _seed(DateTime now) {
    final base = _day(now);
    final seeds = <Habit>[
      Habit(
        id: 'seed-stretch',
        name: 'Morning stretch',
        icon: Icons.self_improvement,
        colorValue: habitColorChoices[0],
        createdAt: base,
      ),
      Habit(
        id: 'seed-water',
        name: 'Drink more water',
        icon: Icons.water_drop_outlined,
        colorValue: habitColorChoices[1],
        createdAt: base,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        colorValue: habitColorChoices[2],
        createdAt: base,
      ),
      Habit(
        id: 'seed-walk',
        name: 'Evening walk',
        icon: Icons.directions_walk,
        colorValue: habitColorChoices[3],
        createdAt: base,
      ),
    ];
    _habits.addAll(seeds);

    const patterns = <List<int>>[
      <int>[0, 1, 2, 3, 4, 5, 6],
      <int>[0, 1, 3, 4, 6],
      <int>[1, 2, 4, 5],
      <int>[2, 3, 5, 6],
    ];

    for (var index = 0; index < seeds.length; index++) {
      for (final offset in patterns[index]) {
        final key = dateKey(base.subtract(Duration(days: offset)));
        _completions.putIfAbsent(key, () => <String>{}).add(seeds[index].id);
      }
    }
  }
}
