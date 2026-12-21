import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTracker extends ChangeNotifier {
  HabitTracker.seeded()
      : startDate = _dateOnly(DateTime.now()).subtract(
          const Duration(days: 12),
        ) {
    _addSeedHabit(
      title: 'Drink 2L of water',
      icon: Icons.water_drop_rounded,
      color: kHabitColors[0],
      days: const <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
    );
    _addSeedHabit(
      title: 'Walk for 20 minutes',
      icon: Icons.directions_walk_rounded,
      color: kHabitColors[1],
      days: const <int>[0, 1, 3, 4, 6, 7, 9, 10, 11],
    );
    _addSeedHabit(
      title: 'Take 10 slow breaths',
      icon: Icons.self_improvement_rounded,
      color: kHabitColors[2],
      days: const <int>[1, 2, 4, 5, 7, 8, 10, 11],
    );
    selectedDay = currentDay;
  }

  static const int challengeLength = 75;

  final DateTime startDate;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  late int selectedDay;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get currentDay {
    final int diff = _dateOnly(DateTime.now()).difference(startDate).inDays;
    if (diff < 0) {
      return 0;
    }
    if (diff >= challengeLength) {
      return challengeLength - 1;
    }
    return diff;
  }

  bool get isViewingToday => selectedDay == currentDay;

  int get daysRemaining => challengeLength - currentDay - 1;

  DateTime dateForDay(int day) => startDate.add(Duration(days: day));

  int doneForDay(int day) =>
      _habits.where((Habit habit) => habit.isDone(day)).length;

  double fractionForDay(int day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneForDay(day) / _habits.length;
  }

  bool isPerfectDay(int day) =>
      _habits.isNotEmpty && doneForDay(day) == _habits.length;

  int get currentStreak {
    int cursor = currentDay;
    if (!_hasCheckIn(cursor)) {
      cursor -= 1;
    }
    int count = 0;
    while (cursor >= 0 && _hasCheckIn(cursor)) {
      count += 1;
      cursor -= 1;
    }
    return count;
  }

  int get bestStreak {
    int best = 0;
    int running = 0;
    for (int day = 0; day <= currentDay; day++) {
      if (_hasCheckIn(day)) {
        running += 1;
        if (running > best) {
          best = running;
        }
      } else {
        running = 0;
      }
    }
    return best;
  }

  int get perfectDays {
    int count = 0;
    for (int day = 0; day <= currentDay; day++) {
      if (isPerfectDay(day)) {
        count += 1;
      }
    }
    return count;
  }

  int get totalCheckIns => _habits.fold<int>(
        0,
        (int sum, Habit habit) => sum + habit.totalCheckIns,
      );

  int streakFor(Habit habit) => habit.streakEndingAt(currentDay);

  void selectDay(int day) {
    final int clamped = day < 0
        ? 0
        : day > currentDay
            ? currentDay
            : day;
    if (clamped == selectedDay) {
      return;
    }
    selectedDay = clamped;
    notifyListeners();
  }

  void previousDay() => selectDay(selectedDay - 1);

  void nextDay() => selectDay(selectedDay + 1);

  void goToToday() => selectDay(currentDay);

  void toggleHabit(Habit habit, int day) {
    if (day < 0 || day > currentDay) {
      return;
    }
    habit.setDone(day, !habit.isDone(day));
    notifyListeners();
  }

  void completeDay(int day) {
    if (day < 0 || day > currentDay) {
      return;
    }
    for (final Habit habit in _habits) {
      habit.setDone(day, true);
    }
    notifyListeners();
  }

  void clearDay(int day) {
    for (final Habit habit in _habits) {
      habit.setDone(day, false);
    }
    notifyListeners();
  }

  void addHabit({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        title: title,
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String title,
    required IconData icon,
    required Color color,
  }) {
    habit.title = title;
    habit.icon = icon;
    habit.color = color;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _addSeedHabit({
    required String title,
    required IconData icon,
    required Color color,
    required List<int> days,
  }) {
    _habits.add(
      Habit(
        id: 'seed-${_nextId++}',
        title: title,
        icon: icon,
        color: color,
        completedDays: days.toSet(),
      ),
    );
  }

  bool _hasCheckIn(int day) => _habits.any((Habit habit) => habit.isDone(day));

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
