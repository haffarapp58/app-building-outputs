import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_labels.dart';

@immutable
class DaySummary {
  const DaySummary({
    required this.date,
    required this.key,
    required this.completed,
    required this.total,
    required this.isToday,
  });

  final DateTime date;
  final String key;
  final int completed;
  final int total;
  final bool isToday;

  double get rate {
    if (total <= 0) {
      return 0;
    }
    return (completed / total).clamp(0.0, 1.0);
  }

  bool get isComplete => total > 0 && completed >= total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _today = _dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  static const List<List<bool>> _seedPattern = [
    [true, true, true, true],
    [true, true, false, true],
    [true, false, false, true],
    [true, true, true, true],
    [true, true, true, true],
    [true, true, true, true],
  ];

  final List<Habit> _habits = [];
  final Map<String, Set<String>> _done = {};
  final Map<String, int> _totals = {};

  DateTime _today;
  int _nextId = 100;

  static DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String get _todayKey => dateKey(_today);

  DateTime get today => _today;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  void _seed() {
    _habits.addAll(const [
      Habit(
        id: 'h1',
        name: 'Morning stretch',
        icon: HabitIconOption(
          id: 'stretch',
          label: 'Stretch',
          icon: Icons.self_improvement_rounded,
        ),
        color: Color(0xFF1F7A5A),
        period: HabitPeriod.morning,
      ),
      Habit(
        id: 'h2',
        name: 'Drink 2L water',
        icon: HabitIconOption(
          id: 'water',
          label: 'Water',
          icon: Icons.water_drop_rounded,
        ),
        color: Color(0xFF2D6CDF),
        period: HabitPeriod.anytime,
      ),
      Habit(
        id: 'h3',
        name: 'Read 10 pages',
        icon: HabitIconOption(
          id: 'read',
          label: 'Read',
          icon: Icons.menu_book_rounded,
        ),
        color: Color(0xFF9A6B00),
        period: HabitPeriod.evening,
      ),
      Habit(
        id: 'h4',
        name: 'Walk 20 minutes',
        icon: HabitIconOption(
          id: 'walk',
          label: 'Walk',
          icon: Icons.directions_walk_rounded,
        ),
        color: Color(0xFFD3651F),
        period: HabitPeriod.afternoon,
      ),
    ]);

    for (var index = 0; index < _seedPattern.length; index++) {
      final offset = 6 - index;
      final date = DateTime(_today.year, _today.month, _today.day - offset);
      final key = dateKey(date);
      final pattern = _seedPattern[index];
      _done[key] = {
        for (var habitIndex = 0; habitIndex < pattern.length; habitIndex++)
          if (pattern[habitIndex]) _habits[habitIndex].id,
      };
      _totals[key] = _habits.length;
    }

    _done[_todayKey] = <String>{};
    _totals[_todayKey] = _habits.length;
  }

  bool isDoneToday(String habitId) {
    return _done[_todayKey]?.contains(habitId) ?? false;
  }

  int get doneTodayCount {
    final done = _done[_todayKey];
    if (done == null) {
      return 0;
    }
    return _habits.where((habit) => done.contains(habit.id)).length;
  }

  double get todayRate {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneTodayCount / _habits.length;
  }

  bool get allDoneToday {
    return _habits.isNotEmpty && doneTodayCount == _habits.length;
  }

  void toggleHabit(String habitId) {
    final exists = _habits.any((habit) => habit.id == habitId);
    if (!exists) {
      return;
    }
    final done = _done.putIfAbsent(_todayKey, () => <String>{});
    if (!done.remove(habitId)) {
      done.add(habitId);
    }
    _totals[_todayKey] = _habits.length;
    notifyListeners();
  }

  Habit addHabit(HabitDraft draft) {
    final habit = Habit(
      id: 'h${_nextId++}',
      name: draft.name,
      icon: draft.icon,
      color: draft.color,
      period: draft.period,
    );
    _habits.add(habit);
    _totals[_todayKey] = _habits.length;
    notifyListeners();
    return habit;
  }

  void updateHabit(String habitId, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index < 0) {
      return;
    }
    _habits[index] = Habit(
      id: habitId,
      name: draft.name,
      icon: draft.icon,
      color: draft.color,
      period: draft.period,
    );
    notifyListeners();
  }

  int indexOfHabit(String habitId) {
    return _habits.indexWhere((habit) => habit.id == habitId);
  }

  int deleteHabit(String habitId) {
    final index = indexOfHabit(habitId);
    if (index < 0) {
      return -1;
    }
    _habits.removeAt(index);
    _done[_todayKey]?.remove(habitId);
    _totals[_todayKey] = _habits.length;
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    if (indexOfHabit(habit.id) >= 0) {
      return;
    }
    _habits.insert(index.clamp(0, _habits.length), habit);
    _totals[_todayKey] = _habits.length;
    notifyListeners();
  }

  DaySummary _summaryFor(DateTime date) {
    final key = dateKey(date);
    final isToday = key == _todayKey;
    if (isToday) {
      return DaySummary(
        date: date,
        key: key,
        completed: doneTodayCount,
        total: _habits.length,
        isToday: true,
      );
    }

    final total = _totals[key] ?? 0;
    var completed = _done[key]?.length ?? 0;
    if (completed > total) {
      completed = total;
    }
    return DaySummary(
      date: date,
      key: key,
      completed: completed,
      total: total,
      isToday: false,
    );
  }

  List<DateTime> get weekDates {
    return List<DateTime>.generate(7, (index) {
      return DateTime(_today.year, _today.month, _today.day - (6 - index));
    });
  }

  List<DaySummary> get weekDays {
    return weekDates.map(_summaryFor).toList(growable: false);
  }

  int get weeklyCompleteDays {
    return weekDays.where((day) => day.isComplete).length;
  }

  double get weeklyRate {
    var completed = 0;
    var total = 0;
    for (final day in weekDays) {
      completed += day.completed;
      total += day.total;
    }
    if (total <= 0) {
      return 0;
    }
    return completed / total;
  }

  int get currentStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    var streak = 0;
    if (allDoneToday) {
      streak++;
    }
    for (var offset = 1; offset <= 6; offset++) {
      final date = DateTime(_today.year, _today.month, _today.day - offset);
      if (_summaryFor(date).isComplete) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  int get bestStreak {
    var best = 0;
    var run = 0;
    for (final day in weekDays) {
      if (day.isComplete) {
        run++;
        if (run > best) {
          best = run;
        }
      } else {
        run = 0;
      }
    }
    return best;
  }

  bool habitDoneOn(Habit habit, DateTime date) {
    return _done[dateKey(date)]?.contains(habit.id) ?? false;
  }

  int habitWeekCount(Habit habit) {
    return weekDates.where((date) => habitDoneOn(habit, date)).length;
  }
}
