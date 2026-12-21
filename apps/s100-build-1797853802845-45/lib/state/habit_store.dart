import 'package:flutter/foundation.dart';

import '../models/habit.dart';

@immutable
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
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today => _startOfDay(DateTime.now());

  int get completedToday => completedOn(today);

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get totalCheckIns =>
      _habits.fold(0, (total, habit) => total + habit.totalCompletions);

  int get bestStreak {
    var best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.bestStreak();
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  double progressOn(DateTime date) =>
      _habits.isEmpty ? 0 : completedOn(date) / _habits.length;

  List<DayProgress> recentDays(int count) {
    final now = today;
    return List<DayProgress>.generate(count, (index) {
      final date = now.subtract(Duration(days: count - 1 - index));
      return DayProgress(
        date: date,
        completed: completedOn(date),
        total: _habits.length,
      );
    });
  }

  void toggleHabit(String id, {DateTime? date}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].toggledOn(date ?? DateTime.now());
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final now = DateTime.now();
    final habit = Habit(
      id: 'habit-${now.microsecondsSinceEpoch}',
      name: name.trim(),
      emoji: emoji,
      createdAt: now,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(String id, {required String name, required String emoji}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      emoji: emoji,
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

  void restoreHabit(Habit habit) {
    if (_habits.any((item) => item.id == habit.id)) {
      return;
    }
    _habits.add(habit);
    notifyListeners();
  }

  void clearToday() {
    final now = DateTime.now();
    var changed = false;
    for (var index = 0; index < _habits.length; index++) {
      if (_habits[index].isCompletedOn(now)) {
        _habits[index] = _habits[index].toggledOn(now);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void _seed() {
    final now = DateTime.now();
    DateTime daysAgo(int days) =>
        _startOfDay(now).subtract(Duration(days: days));
    Set<String> keys(Iterable<int> offsets) =>
        offsets.map((offset) => Habit.dayKey(daysAgo(offset))).toSet();

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        createdAt: daysAgo(30),
        completedDays: keys(<int>[1, 2, 3, 5]),
      ),
      Habit(
        id: 'habit-walk',
        name: 'Take a 10 minute walk',
        emoji: '🚶',
        createdAt: daysAgo(20),
        completedDays: keys(<int>[1, 2, 4, 6]),
      ),
      Habit(
        id: 'habit-read',
        name: 'Read 5 pages',
        emoji: '📖',
        createdAt: daysAgo(14),
        completedDays: keys(<int>[2, 3, 5]),
      ),
      Habit(
        id: 'habit-stretch',
        name: 'Stretch before bed',
        emoji: '🧘',
        createdAt: daysAgo(10),
        completedDays: keys(<int>[1, 3, 4]),
      ),
    ]);
  }

  static DateTime _startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
