import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  final Set<String> _completed = <String>{};
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalCheckIns => _completed.length;

  int get bestStreak {
    var best = 0;
    for (final Habit habit in _habits) {
      best = math.max(best, currentStreak(habit));
    }
    return best;
  }

  double get weekCompletion {
    if (_habits.isEmpty) {
      return 0;
    }
    final List<DateTime> days = lastDays(7);
    var completed = 0;
    for (final DateTime day in days) {
      completed += completedOn(day);
    }
    return completed / (_habits.length * days.length);
  }

  static String _key(String habitId, DateTime date) =>
      '$habitId|${date.year}-${date.month}-${date.day}';

  bool isDone(Habit habit, [DateTime? date]) {
    final DateTime day = dateOnly(date ?? DateTime.now());
    return _completed.contains(_key(habit.id, day));
  }

  int completedOn(DateTime date) {
    var count = 0;
    for (final Habit habit in _habits) {
      if (isDone(habit, date)) {
        count++;
      }
    }
    return count;
  }

  double completionForDate(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  int currentStreak(Habit habit) {
    DateTime day = dateOnly(DateTime.now());
    if (!isDone(habit, day)) {
      day = addDays(day, -1);
    }
    var streak = 0;
    while (isDone(habit, day)) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int weekCount(Habit habit) {
    var count = 0;
    for (final DateTime day in lastDays(7)) {
      if (isDone(habit, day)) {
        count++;
      }
    }
    return count;
  }

  double weekRate(Habit habit) => weekCount(habit) / 7;

  void toggle(Habit habit, [DateTime? date]) {
    final DateTime day = dateOnly(date ?? DateTime.now());
    final String key = _key(habit.id, day);
    if (!_completed.remove(key)) {
      _completed.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final Habit habit = Habit(
      id: 'h${_nextId++}',
      name: name,
      emoji: emoji,
      colorValue: colorValue,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final int index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit.copyWith(
      name: name,
      emoji: emoji,
      colorValue: colorValue,
    );
    notifyListeners();
  }

  ({Habit habit, int index, List<String> keys})? removeHabit(Habit habit) {
    final int index = _habits.indexOf(habit);
    if (index == -1) {
      return null;
    }
    _habits.removeAt(index);
    final String prefix = '${habit.id}|';
    final List<String> removedKeys =
        _completed.where((String key) => key.startsWith(prefix)).toList();
    _completed.removeAll(removedKeys);
    notifyListeners();
    return (habit: habit, index: index, keys: removedKeys);
  }

  void restoreHabit(Habit habit, int index, Iterable<String> keys) {
    final int safeIndex = math.min(math.max(index, 0), _habits.length);
    _habits.insert(safeIndex, habit);
    _completed.addAll(keys);
    notifyListeners();
  }

  void _seed() {
    _habits.addAll(const <Habit>[
      Habit(
        id: 'h0',
        name: 'Drink water',
        emoji: '💧',
        colorValue: 0xFF00796B,
      ),
      Habit(
        id: 'h1',
        name: 'Read 10 pages',
        emoji: '📖',
        colorValue: 0xFF4F5BD5,
      ),
      Habit(
        id: 'h2',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        colorValue: 0xFFB4541F,
      ),
      Habit(
        id: 'h3',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
        colorValue: 0xFF7A5AF8,
      ),
    ]);
    _nextId = _habits.length;

    final DateTime today = dateOnly(DateTime.now());
    for (var back = 1; back <= 6; back++) {
      final DateTime day = addDays(today, -back);
      for (var index = 0; index < _habits.length; index++) {
        if ((back + index) % 3 != 0) {
          _completed.add(_key(_habits[index].id, day));
        }
      }
    }
  }
}
