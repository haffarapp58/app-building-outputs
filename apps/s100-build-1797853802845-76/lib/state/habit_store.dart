import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DayProgress {
  const DayProgress({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore.seeded({DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final seeds = <({String name, String emoji, int color, List<int> offsets})>[
      (
        name: 'Drink water',
        emoji: '💧',
        color: 0,
        offsets: [0, -1, -2, -3, -4, -5, -6],
      ),
      (
        name: 'Read 10 pages',
        emoji: '📖',
        color: 1,
        offsets: [-1, -2, -3, -5, -8, -9],
      ),
      (
        name: 'Walk outside',
        emoji: '🚶',
        color: 2,
        offsets: [-1, -3, -4, -6, -9],
      ),
      (
        name: 'Tidy your space',
        emoji: '🧹',
        color: 3,
        offsets: [-2, -4, -7],
      ),
    ];
    for (final seed in seeds) {
      _habits.add(
        Habit(
          id: 'habit-${_nextId++}',
          name: seed.name,
          emoji: seed.emoji,
          colorSeed: seed.color,
          createdAt: addDays(today, -30),
          completedDates: {
            for (final offset in seed.offsets) dateKey(addDays(today, offset)),
          },
        ),
      );
    }
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  DateTime get today => dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  int get totalHabits => _habits.length;

  int get doneToday => _habits.where((habit) => habit.isDone(today)).length;

  double get todayProgress => totalHabits == 0 ? 0 : doneToday / totalHabits;

  int get bestStreak =>
      _habits.fold(0, (best, habit) => math.max(best, habit.streak(today)));

  int get totalCheckIns =>
      _habits.fold(0, (total, habit) => total + habit.completedDates.length);

  List<DayProgress> lastSevenDays() {
    final reference = today;
    return List<DayProgress>.generate(7, (index) {
      final day = addDays(reference, index - 6);
      final completed = _habits.where((habit) => habit.isDone(day)).length;
      return DayProgress(
        day: day,
        completed: completed,
        total: _habits.length,
      );
    });
  }

  int get weeklyCompleted =>
      _habits.fold(0, (total, habit) => total + habit.completionsInLast(today, 7));

  int get weeklyPossible => totalHabits * 7;

  double get weeklyRate =>
      weeklyPossible == 0 ? 0 : weeklyCompleted / weeklyPossible;

  double weeklyRateFor(Habit habit) => habit.completionsInLast(today, 7) / 7;

  void toggleToday(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    final habit = _habits[index];
    final key = dateKey(today);
    final updated = Set<String>.of(habit.completedDates);
    if (!updated.remove(key)) {
      updated.add(key);
    }
    _habits[index] = habit.copyWith(completedDates: updated);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorSeed,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        colorSeed: colorSeed,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    if (habitById(habit.id) != null) {
      return;
    }
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }
}
