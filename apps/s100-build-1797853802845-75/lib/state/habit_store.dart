import 'package:flutter/material.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
    required this.isToday,
    required this.isFuture,
  });

  final DateTime date;
  final int completed;
  final int total;
  final bool isToday;
  final bool isFuture;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _startDate = _dateOnly(DateTime.now()).subtract(const Duration(days: 11));
    _seedHabits();
    _seedHistory();
  }

  static const int challengeLength = 75;

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completed = <String, Set<String>>{};
  late DateTime _startDate;
  bool _hapticsEnabled = true;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get hapticsEnabled => _hapticsEnabled;
  DateTime get startDate => _startDate;
  DateTime get today => _dateOnly(DateTime.now());

  int get dayNumber {
    final elapsed = today.difference(_dateOnly(_startDate)).inDays + 1;
    if (elapsed < 1) return 1;
    if (elapsed > challengeLength) return challengeLength;
    return elapsed;
  }

  int get elapsedDays => today.difference(_dateOnly(_startDate)).inDays + 1;

  int get daysRemaining =>
      (challengeLength - dayNumber).clamp(0, challengeLength);

  Set<String> get _todaySet => _completed[_key(today)] ?? const <String>{};

  int get completedTodayCount =>
      _habits.where((habit) => _todaySet.contains(habit.id)).length;

  double get todayProgress {
    if (_habits.isEmpty) return 0;
    return completedTodayCount / _habits.length;
  }

  bool isCompleted(Habit habit) => _todaySet.contains(habit.id);

  void toggleHabit(Habit habit) {
    final key = _key(today);
    final set = _completed.putIfAbsent(key, () => <String>{});
    if (!set.add(habit.id)) {
      set.remove(habit.id);
    }
    if (set.isEmpty) {
      _completed.remove(key);
    }
    notifyListeners();
  }

  void clearToday() {
    if (_completed.remove(_key(today)) != null) {
      notifyListeners();
    }
  }

  void addHabit({
    required String title,
    required String emoji,
    required Color color,
  }) {
    final id = 'h${DateTime.now().microsecondsSinceEpoch}';
    _habits.add(Habit(id: id, title: title, emoji: emoji, color: color));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    for (final set in _completed.values) {
      set.remove(id);
    }
    _completed.removeWhere((_, set) => set.isEmpty);
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    notifyListeners();
  }

  void restartChallenge() {
    _startDate = today;
    _completed.clear();
    notifyListeners();
  }

  bool _isDoneOn(String habitId, DateTime date) =>
      (_completed[_key(date)] ?? const <String>{}).contains(habitId);

  int currentStreakFor(Habit habit) {
    var cursor = today;
    var streak = 0;
    if (!_isDoneOn(habit.id, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    final start = _dateOnly(_startDate);
    while (!cursor.isBefore(start) && _isDoneOn(habit.id, cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreakFor(Habit habit) {
    final start = _dateOnly(_startDate);
    final end = today;
    var best = 0;
    var run = 0;
    for (var date = start;
        !date.isAfter(end);
        date = date.add(const Duration(days: 1))) {
      if (_isDoneOn(habit.id, date)) {
        run += 1;
        if (run > best) best = run;
      } else {
        run = 0;
      }
    }
    return best;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = bestStreakFor(habit);
      if (value > best) best = value;
    }
    return best;
  }

  int completionCountFor(Habit habit) {
    var count = 0;
    for (final set in _completed.values) {
      if (set.contains(habit.id)) count += 1;
    }
    return count;
  }

  double completionRateFor(Habit habit) {
    final elapsed = elapsedDays;
    if (elapsed <= 0) return 0;
    return (completionCountFor(habit) / elapsed).clamp(0.0, 1.0);
  }

  int get totalCheckIns {
    var count = 0;
    for (final set in _completed.values) {
      count += set.length;
    }
    return count;
  }

  int get perfectDays {
    if (_habits.isEmpty) return 0;
    var count = 0;
    final start = _dateOnly(_startDate);
    final end = today;
    for (var date = start;
        !date.isAfter(end);
        date = date.add(const Duration(days: 1))) {
      final set = _completed[_key(date)] ?? const <String>{};
      if (_habits.every((habit) => set.contains(habit.id))) {
        count += 1;
      }
    }
    return count;
  }

  double get overallCompletionRate {
    if (_habits.isEmpty) return 0;
    final elapsed = elapsedDays.clamp(1, challengeLength);
    final possible = _habits.length * elapsed;
    return (totalCheckIns / possible).clamp(0.0, 1.0);
  }

  List<DayProgress> get challengeDays {
    final start = _dateOnly(_startDate);
    final current = today;
    return List<DayProgress>.generate(challengeLength, (index) {
      final date = start.add(Duration(days: index));
      final set = _completed[_key(date)] ?? const <String>{};
      final completed = _habits.where((habit) => set.contains(habit.id)).length;
      return DayProgress(
        date: date,
        completed: completed,
        total: _habits.length,
        isToday: _isSameDay(date, current),
        isFuture: date.isAfter(current),
      );
    });
  }

  void _seedHabits() {
    _habits.addAll(const <Habit>[
      Habit(
        id: 'breathe',
        title: 'Breathe for 5 minutes',
        emoji: '🧘',
        color: Color(0xFF00696D),
      ),
      Habit(
        id: 'walk',
        title: 'Walk for 20 minutes',
        emoji: '🚶',
        color: Color(0xFF2E7D32),
      ),
      Habit(
        id: 'water',
        title: 'Drink 8 glasses of water',
        emoji: '💧',
        color: Color(0xFF1565C0),
      ),
      Habit(
        id: 'read',
        title: 'Read 10 pages',
        emoji: '📖',
        color: Color(0xFF6A1B9A),
      ),
      Habit(
        id: 'unwind',
        title: 'Screen-free wind down',
        emoji: '🌙',
        color: Color(0xFFAD1457),
      ),
    ]);
  }

  void _seedHistory() {
    final start = _dateOnly(_startDate);
    for (var day = 0; day < 11; day++) {
      final date = start.add(Duration(days: day));
      final set = <String>{};
      final perfectDay = day >= 9;
      for (var index = 0; index < _habits.length; index++) {
        final value = (index * 13 + day * 7 + 3) % 11;
        if (perfectDay || value < 6) {
          set.add(_habits[index].id);
        }
      }
      if (set.isNotEmpty) {
        _completed[_key(date)] = set;
      }
    }
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String _key(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
