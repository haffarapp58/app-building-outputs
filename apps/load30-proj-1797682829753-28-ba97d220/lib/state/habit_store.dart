import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get habitCount => _habits.length;

  void _seed(DateTime now) {
    final DateTime today = dateOnly(now);
    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDates: <DateTime>[
          for (final int offset in <int>[0, 1, 2, 4]) addDays(today, -offset),
        ],
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📚',
        completedDates: <DateTime>[
          for (final int offset in <int>[1, 2]) addDays(today, -offset),
        ],
      ),
      Habit(
        id: 'seed-walk',
        name: 'Walk 20 minutes',
        emoji: '🚶',
        completedDates: <DateTime>[
          for (final int offset in <int>[0, 2, 3, 4, 5]) addDays(today, -offset),
        ],
      ),
    ]);
  }

  Habit addHabit({required String name, required String emoji}) {
    final Habit habit = Habit(
      id: 'custom-${_idCounter++}',
      name: name.trim(),
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  Habit? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    _habits.add(habit);
    notifyListeners();
  }

  void toggleHabit(String id, DateTime day) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index].toggle(day);
    notifyListeners();
  }

  void clearAll() {
    if (_habits.isEmpty) {
      return;
    }
    _habits.clear();
    notifyListeners();
  }

  int completedOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isCompletedOn(day)).length;

  double completionRateOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(day) / _habits.length;
  }

  int completedInLastDays(DateTime today, int days) {
    var total = 0;
    for (var offset = 0; offset < days; offset++) {
      total += completedOn(addDays(today, -offset));
    }
    return total;
  }

  double weeklyCompletionRate(DateTime today) {
    if (_habits.isEmpty) {
      return 0;
    }
    var sum = 0.0;
    for (var offset = 0; offset < 7; offset++) {
      sum += completionRateOn(addDays(today, -offset));
    }
    return sum / 7;
  }
}
