import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

import 'date_helpers.dart';
import 'models.dart';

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

  double get ratio => total == 0 ? 0 : completed / total;
  bool get hasCheckIn => completed > 0;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today, bool seed = true})
      : _today = dateOnly(today ?? DateTime.now()) {
    if (seed) {
      _seed();
    }
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  DateTime get today => _today;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get hasHabits => _habits.isNotEmpty;
  int get totalHabits => _habits.length;
  int get completedToday => completedCountOn(_today);
  double get todayProgress => totalHabits == 0 ? 0 : completedToday / totalHabits;
  int get remainingToday => totalHabits - completedToday;

  bool isCompletedToday(Habit habit) => habit.isCompletedOn(_today);

  int totalHabitsOn(DateTime day) {
    final date = dateOnly(day);
    var count = 0;
    for (final habit in _habits) {
      if (!habit.createdOn.isAfter(date)) {
        count++;
      }
    }
    return count;
  }

  int completedCountOn(DateTime day) {
    final date = dateOnly(day);
    var count = 0;
    for (final habit in _habits) {
      if (!habit.createdOn.isAfter(date) && habit.isCompletedOn(date)) {
        count++;
      }
    }
    return count;
  }

  double completionRatioOn(DateTime day) {
    final total = totalHabitsOn(day);
    if (total == 0) {
      return 0;
    }
    return completedCountOn(day) / total;
  }

  List<DaySummary> summariesEndingOn(DateTime end, int days) {
    return List<DaySummary>.generate(days, (index) {
      final date = addDays(end, -(days - 1 - index));
      return DaySummary(
        date: date,
        completed: completedCountOn(date),
        total: totalHabitsOn(date),
      );
    });
  }

  List<DaySummary> get lastSevenDays => summariesEndingOn(_today, 7);

  List<DaySummary> get fiveWeekSummaries {
    final monday = addDays(_today, -(_today.weekday - 1));
    final start = addDays(monday, -28);
    return List<DaySummary>.generate(35, (index) {
      final date = addDays(start, index);
      return DaySummary(
        date: date,
        completed: completedCountOn(date),
        total: totalHabitsOn(date),
      );
    });
  }

  int currentStreak(Habit habit) {
    var cursor = _today;
    if (!habit.isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (habit.isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int habitRate(Habit habit, {int days = 7}) {
    final windowStart = addDays(_today, -(days - 1));
    final start = habit.createdOn.isAfter(windowStart) ? habit.createdOn : windowStart;
    final span = daysBetween(start, _today) + 1;
    if (span <= 0) {
      return 0;
    }
    var hits = 0;
    for (var index = 0; index < span; index++) {
      if (habit.isCompletedOn(addDays(start, index))) {
        hits++;
      }
    }
    return ((hits / span) * 100).round();
  }

  List<Habit> habitsByStreak() {
    final ranked = List<Habit>.of(_habits);
    ranked.sort((a, b) {
      final byStreak = currentStreak(b).compareTo(currentStreak(a));
      if (byStreak != 0) {
        return byStreak;
      }
      final byRate = habitRate(b).compareTo(habitRate(a));
      if (byRate != 0) {
        return byRate;
      }
      return a.id.compareTo(b.id);
    });
    return ranked;
  }

  Habit addHabit({
    required String name,
    required HabitIconOption icon,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'A habit needs a name');
    }
    final habit = Habit(
      id: _newId(),
      name: trimmed,
      icon: icon,
      color: color,
      createdOn: _today,
      completedDates: const <String>{},
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required HabitIconOption icon,
    required Color color,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits[index] = _habits[index].copyWith(name: trimmed, icon: icon, color: color);
    notifyListeners();
  }

  bool toggleHabit(String id, {DateTime? on}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return false;
    }
    final day = dateOnly(on ?? _today);
    final key = dateKey(day);
    final nextDates = Set<String>.of(_habits[index].completedDates);
    final nowDone = !nextDates.remove(key);
    if (nowDone) {
      nextDates.add(key);
    }
    _habits[index] = _habits[index].copyWith(completedDates: nextDates);
    notifyListeners();
    return nowDone;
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

  void restoreHabit(Habit habit, {int? atIndex}) {
    if (_habits.any((existing) => existing.id == habit.id)) {
      return;
    }
    if (atIndex == null || atIndex < 0 || atIndex > _habits.length) {
      _habits.add(habit);
    } else {
      _habits.insert(atIndex, habit);
    }
    notifyListeners();
  }

  String _newId() => 'habit-${_nextId++}';

  void _seed() {
    final start = addDays(_today, -34);

    Set<String> pattern(bool Function(int daysAgo) isDone) {
      final dates = <String>{};
      for (var daysAgo = 34; daysAgo >= 0; daysAgo--) {
        if (isDone(daysAgo)) {
          dates.add(dateKey(addDays(_today, -daysAgo)));
        }
      }
      return dates;
    }

    _habits.addAll(<Habit>[
      Habit(
        id: _newId(),
        name: 'Drink water',
        icon: habitIcons[0],
        color: habitColors[0].color,
        createdOn: start,
        completedDates: pattern((daysAgo) => daysAgo == 0 || daysAgo % 6 != 0),
      ),
      Habit(
        id: _newId(),
        name: '10-minute stretch',
        icon: habitIcons[1],
        color: habitColors[1].color,
        createdOn: start,
        completedDates: pattern((daysAgo) => daysAgo < 4 || daysAgo % 7 != 4),
      ),
      Habit(
        id: _newId(),
        name: 'Walk outside',
        icon: habitIcons[2],
        color: habitColors[2].color,
        createdOn: start,
        completedDates: pattern((daysAgo) => daysAgo > 0 && daysAgo % 3 != 0),
      ),
      Habit(
        id: _newId(),
        name: 'Phone away by 10',
        icon: habitIcons[3],
        color: habitColors[4].color,
        createdOn: start,
        completedDates: pattern(
          (daysAgo) => daysAgo > 0 && (daysAgo % 4 == 0 || daysAgo % 4 == 1),
        ),
      ),
    ]);
  }
}
