import 'package:flutter/foundation.dart';

import '../models/habit.dart';

@immutable
class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get rate => total == 0 ? 0 : completed / total;
}

class HabitTracker extends ChangeNotifier {
  HabitTracker({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  static DateTime _addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedTodayCount {
    final key = dateKey(today);
    return _habits.where((habit) => habit.isCompletedOn(key)).length;
  }

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedTodayCount / _habits.length;

  List<DateTime> get lastSevenDates {
    final current = today;
    return List<DateTime>.generate(7, (index) => _addDays(current, index - 6));
  }

  bool isCompleted(String habitId, [DateTime? date]) {
    final habit = _habitById(habitId);
    if (habit == null) return false;
    return habit.isCompletedOn(dateKey(date ?? today));
  }

  List<DaySummary> get lastSevenDays {
    final current = today;
    return List<DaySummary>.generate(7, (index) {
      final date = _addDays(current, index - 6);
      final key = dateKey(date);
      var completed = 0;
      var total = 0;
      for (final habit in _habits) {
        final created = dateOnly(habit.createdAt);
        final existed = !created.isAfter(date);
        if (!existed) continue;
        total++;
        if (habit.isCompletedOn(key)) completed++;
      }
      return DaySummary(date: date, completed: completed, total: total);
    });
  }

  double get weeklyCompletionRate {
    final days = lastSevenDays;
    var completed = 0;
    var total = 0;
    for (final day in days) {
      completed += day.completed;
      total += day.total;
    }
    return total == 0 ? 0 : completed / total;
  }

  int get weeklyCheckIns =>
      lastSevenDays.fold<int>(0, (sum, day) => sum + day.completed);

  int currentStreak(Habit habit) {
    var cursor = today;
    if (!habit.isCompletedOn(dateKey(cursor))) {
      cursor = _addDays(cursor, -1);
    }
    var streak = 0;
    while (habit.isCompletedOn(dateKey(cursor))) {
      streak++;
      cursor = _addDays(cursor, -1);
    }
    return streak;
  }

  int get bestActiveStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  void toggleToday(String habitId) {
    final habit = _habitById(habitId);
    if (habit == null) return;
    final key = dateKey(today);
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required HabitIcon icon,
    required HabitTone tone,
  }) {
    final trimmed = name.trim();
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: trimmed.isEmpty ? 'New habit' : trimmed,
      icon: icon,
      tone: tone,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String habitId, {
    required String name,
    required HabitIcon icon,
    required HabitTone tone,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;
    final trimmed = name.trim();
    _habits[index] = _habits[index].copyWith(
      name: trimmed.isEmpty ? _habits[index].name : trimmed,
      icon: icon,
      tone: tone,
    );
    notifyListeners();
  }

  ({Habit habit, int index})? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return null;
    final habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((existing) => existing.id == habit.id)) return;
    final at = index < 0
        ? 0
        : index > _habits.length
            ? _habits.length
            : index;
    _habits.insert(at, habit);
    notifyListeners();
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void _seed() {
    final current = today;

    Habit seed({
      required String name,
      required HabitIcon icon,
      required HabitTone tone,
      required List<int> daysAgo,
    }) {
      return Habit(
        id: 'seed-${_nextId++}',
        name: name,
        icon: icon,
        tone: tone,
        createdAt: _addDays(current, -21),
        completedDates: {
          for (final offset in daysAgo) dateKey(_addDays(current, -offset)),
        },
      );
    }

    _habits.addAll(<Habit>[
      seed(
        name: 'Drink water',
        icon: HabitIcon.water,
        tone: HabitTone.blue,
        daysAgo: const [0, 1, 2, 3, 5, 6],
      ),
      seed(
        name: 'Read 10 pages',
        icon: HabitIcon.reading,
        tone: HabitTone.amber,
        daysAgo: const [1, 2, 4, 5],
      ),
      seed(
        name: 'Move for 10 minutes',
        icon: HabitIcon.movement,
        tone: HabitTone.coral,
        daysAgo: const [0, 2, 4, 6],
      ),
      seed(
        name: 'Tidy for 5 minutes',
        icon: HabitIcon.tidy,
        tone: HabitTone.teal,
        daysAgo: const [1, 3, 5],
      ),
    ]);
  }
}
