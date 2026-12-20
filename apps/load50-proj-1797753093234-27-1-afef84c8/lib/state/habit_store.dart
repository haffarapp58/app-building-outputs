import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_labels.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  static const List<int> palette = [
    0xFF2F6F63,
    0xFFB85C38,
    0xFF4F5D9B,
    0xFF9B4B70,
    0xFF6C7A2E,
  ];

  final List<Habit> _habits = [];
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  int get totalToday => _habits.length;

  bool get allDone => _habits.isNotEmpty && completedToday == totalToday;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get weeklyCompletions {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completionsInLast(today, 7);
    }
    return total;
  }

  int get weeklyPossible => _habits.length * 7;

  bool toggleToday(Habit habit) {
    final result = habit.toggle(today);
    notifyListeners();
    return result;
  }

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        colorValue: palette[_habits.length % palette.length],
      ),
    );
    notifyListeners();
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit.name = name;
    habit.emoji = emoji;
    notifyListeners();
  }

  Habit removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
    return habit;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed(DateTime now) {
    final base = dateOnly(now);
    const seeds = [
      ('Drink water', '💧'),
      ('Move for 20 minutes', '🏃'),
      ('Read 10 pages', '📚'),
      ('Meditate', '🧘'),
      ('Tidy your space', '🧹'),
    ];

    for (var index = 0; index < seeds.length; index++) {
      final habit = Habit(
        id: 'habit-${_nextId++}',
        name: seeds[index].$1,
        emoji: seeds[index].$2,
        colorValue: palette[index % palette.length],
      );
      for (var back = 1; back <= 6; back++) {
        if ((index + back) % 3 != 0) {
          habit.completedDays.add(dayKey(base.subtract(Duration(days: back))));
        }
      }
      if (index == 0 || index == 2) {
        habit.completedDays.add(dayKey(base));
      }
      _habits.add(habit);
    }
  }
}
