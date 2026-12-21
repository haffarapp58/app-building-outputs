import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _today = dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  DateTime _today;
  int _nextId = 0;

  DateTime get today => _today;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;
  int get completedToday => _habits.where((habit) => habit.isCompletedOn(_today)).length;

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday / _habits.length;
  }

  List<DateTime> get currentWeek {
    final monday = _today.subtract(Duration(days: _today.weekday - 1));
    return List<DateTime>.generate(7, (index) => monday.add(Duration(days: index)));
  }

  List<DateTime> get elapsedWeekDays =>
      currentWeek.where((day) => !day.isAfter(_today)).toList();

  void refreshToday() {
    final now = dateOnly(DateTime.now());
    if (now != _today) {
      _today = now;
      notifyListeners();
    }
  }

  bool toggleHabit(Habit habit, DateTime date) {
    final completed = habit.toggle(date);
    notifyListeners();
    return completed;
  }

  void addHabit({required String name, required String emoji}) {
    _habits.add(Habit(id: 'habit-${_nextId++}', name: name, emoji: emoji));
    notifyListeners();
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit.name = name;
    habit.emoji = emoji;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final water = Habit(id: 'habit-${_nextId++}', name: 'Drink water', emoji: '💧');
    _completeDaysAgo(water, <int>[0, 1, 2, 3]);

    final read = Habit(id: 'habit-${_nextId++}', name: 'Read ten pages', emoji: '📖');
    _completeDaysAgo(read, <int>[1, 2, 4]);

    final walk = Habit(id: 'habit-${_nextId++}', name: 'Walk for twenty minutes', emoji: '🏃');
    _completeDaysAgo(walk, <int>[0, 1]);

    final meditate = Habit(id: 'habit-${_nextId++}', name: 'Meditate', emoji: '🧘');

    _habits.addAll(<Habit>[water, read, walk, meditate]);
  }

  void _completeDaysAgo(Habit habit, List<int> daysAgo) {
    for (final offset in daysAgo) {
      habit.completedDates.add(dateKey(_today.subtract(Duration(days: offset))));
    }
  }
}
