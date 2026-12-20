import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits})
      : _habits = habits ?? _createSeedHabits(),
        _selectedDate = dateOnly(DateTime.now());

  final List<Habit> _habits;
  DateTime _selectedDate;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  DateTime get selectedDate => _selectedDate;

  DateTime get today => dateOnly(DateTime.now());

  int doneOn(DateTime date) =>
      _habits.where((Habit habit) => habit.isDone(date)).length;

  double progressOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneOn(date) / _habits.length;
  }

  Habit? findById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void selectDate(DateTime date) {
    final DateTime next = dateOnly(date);
    if (dateKey(next) == dateKey(_selectedDate)) {
      return;
    }
    _selectedDate = next;
    notifyListeners();
  }

  void toggleHabit(String id, DateTime date) {
    final Habit? habit = findById(id);
    if (habit == null) {
      return;
    }
    final String key = dateKey(date);
    if (!habit.completions.add(key)) {
      habit.completions.remove(key);
    }
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateHabit(String id, {required String name, required String emoji}) {
    final Habit? habit = findById(id);
    if (habit == null) {
      return;
    }
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    habit
      ..name = trimmed
      ..emoji = emoji;
    notifyListeners();
  }

  void removeHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  int completionsInLastDays(int days, {DateTime? reference}) {
    final DateTime end = dateOnly(reference ?? DateTime.now());
    int count = 0;
    for (int offset = 0; offset < days; offset++) {
      count += doneOn(addDays(end, -offset));
    }
    return count;
  }

  double completionRateLastDays(int days, {DateTime? reference}) {
    if (_habits.isEmpty || days <= 0) {
      return 0;
    }
    final int possible = _habits.length * days;
    return completionsInLastDays(days, reference: reference) / possible;
  }

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak();
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  static List<Habit> _createSeedHabits() {
    final DateTime now = dateOnly(DateTime.now());
    final String yesterday = dateKey(addDays(now, -1));
    final String twoDaysAgo = dateKey(addDays(now, -2));
    final String threeDaysAgo = dateKey(addDays(now, -3));

    return <Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        createdAt: addDays(now, -14),
        completions: <String>{yesterday, twoDaysAgo, threeDaysAgo},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        createdAt: addDays(now, -10),
        completions: <String>{yesterday},
      ),
      Habit(
        id: 'seed-move',
        name: 'Move your body',
        emoji: '🏃',
        createdAt: addDays(now, -7),
      ),
      Habit(
        id: 'seed-tidy',
        name: 'Tidy for 5 minutes',
        emoji: '🧹',
        createdAt: addDays(now, -4),
      ),
    ];
  }
}
