import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitRemoval {
  const HabitRemoval({
    required this.habit,
    required this.index,
    required this.completedKeys,
  });

  final Habit habit;
  final int index;
  final List<String> completedKeys;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _loadSampleData();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completed = <String, Set<String>>{};
  int _nextId = 100;
  bool _hapticsEnabled = true;
  bool _keepCompletedVisible = true;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get hasHabits => _habits.isNotEmpty;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get keepCompletedVisible => _keepCompletedVisible;

  DateTime get today => dateOnly(_clock());
  String get todayKey => dateKey(today);

  int get todayTotal => _habits.length;
  int get todayCompleted => completedCount(today);
  double get todayProgress =>
      todayTotal == 0 ? 0 : todayCompleted / todayTotal;
  double get weekAverage => averageCompletion(7);

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime addDays(DateTime date, int delta) {
    return DateTime(date.year, date.month, date.day + delta);
  }

  static String dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isDone(String habitId, [DateTime? day]) {
    final set = _completed[dateKey(day ?? today)];
    return set != null && set.contains(habitId);
  }

  int completedCount(DateTime day) {
    final set = _completed[dateKey(day)];
    if (set == null || set.isEmpty) return 0;
    var count = 0;
    for (final habit in _habits) {
      if (set.contains(habit.id)) count++;
    }
    return count;
  }

  double dayCompletion(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedCount(day) / _habits.length;
  }

  void toggle(String habitId, {DateTime? day}) {
    if (!_habits.any((habit) => habit.id == habitId)) return;
    final key = dateKey(day ?? today);
    final set = _completed.putIfAbsent(key, () => <String>{});
    if (!set.remove(habitId)) {
      set.add(habitId);
    }
    notifyListeners();
  }

  Habit addHabit(HabitDraft draft) {
    final habit = draft.toHabit('habit-${_nextId++}');
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index < 0) return;
    _habits[index] = updated;
    notifyListeners();
  }

  HabitRemoval? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index < 0) return null;
    final habit = _habits.removeAt(index);
    final completedKeys = <String>[];
    for (final entry in _completed.entries) {
      if (entry.value.remove(habitId)) {
        completedKeys.add(entry.key);
      }
    }
    notifyListeners();
    return HabitRemoval(
      habit: habit,
      index: index,
      completedKeys: completedKeys,
    );
  }

  void restoreHabit(HabitRemoval removal) {
    if (_habits.any((habit) => habit.id == removal.habit.id)) return;
    final index = removal.index < 0
        ? 0
        : (removal.index > _habits.length ? _habits.length : removal.index);
    _habits.insert(index, removal.habit);
    for (final key in removal.completedKeys) {
      _completed.putIfAbsent(key, () => <String>{}).add(removal.habit.id);
    }
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    notifyListeners();
  }

  void setKeepCompletedVisible(bool value) {
    if (_keepCompletedVisible == value) return;
    _keepCompletedVisible = value;
    notifyListeners();
  }

  void resetSampleData() {
    _habits.clear();
    _completed.clear();
    _nextId = 100;
    _loadSampleData();
    notifyListeners();
  }

  int streakFor(Habit habit, {DateTime? asOf}) {
    var cursor = dateOnly(asOf ?? today);
    if (!isDone(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDone(habit.id, cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get topStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DateTime> recentDays(int count) {
    return List<DateTime>.generate(
      count,
      (index) => addDays(today, -(count - 1 - index)),
    );
  }

  int completedInRange(int days) {
    var total = 0;
    for (final day in recentDays(days)) {
      total += completedCount(day);
    }
    return total;
  }

  int possibleInRange(int days) => days * _habits.length;

  double averageCompletion(int days) {
    if (_habits.isEmpty || days <= 0) return 0;
    var total = 0.0;
    for (final day in recentDays(days)) {
      total += dayCompletion(day);
    }
    return total / days;
  }

  int perfectDays(int days) {
    if (_habits.isEmpty) return 0;
    var count = 0;
    for (final day in recentDays(days)) {
      if (completedCount(day) == _habits.length) count++;
    }
    return count;
  }

  double consistencyForHabit(Habit habit, int days) {
    if (days <= 0) return 0;
    var done = 0;
    for (final day in recentDays(days)) {
      if (isDone(habit.id, day)) done++;
    }
    return done / days;
  }

  List<Habit> habitsByConsistency(int days) {
    final sorted = List<Habit>.of(_habits);
    sorted.sort((a, b) {
      final byRate = consistencyForHabit(b, days).compareTo(
        consistencyForHabit(a, days),
      );
      if (byRate != 0) return byRate;
      return a.title.compareTo(b.title);
    });
    return sorted;
  }

  void _markDone(String habitId, DateTime day) {
    _completed.putIfAbsent(dateKey(day), () => <String>{}).add(habitId);
  }

  void _loadSampleData() {
    final samples = <Habit>[
      const Habit(
        id: 'habit-water',
        title: 'Drink 2L water',
        emoji: '💧',
        colorValue: 0xFF00796B,
        dayPart: DayPart.morning,
      ),
      const Habit(
        id: 'habit-stretch',
        title: '10-minute stretch',
        emoji: '🧘',
        colorValue: 0xFFC2185B,
        dayPart: DayPart.morning,
      ),
      const Habit(
        id: 'habit-walk',
        title: 'Walk after lunch',
        emoji: '🚶',
        colorValue: 0xFFE65100,
        dayPart: DayPart.afternoon,
      ),
      const Habit(
        id: 'habit-read',
        title: 'Read 10 pages',
        emoji: '📖',
        colorValue: 0xFF1565C0,
        dayPart: DayPart.evening,
      ),
      const Habit(
        id: 'habit-winddown',
        title: 'Screen-free wind down',
        emoji: '🌙',
        colorValue: 0xFF5E35B1,
        dayPart: DayPart.evening,
      ),
    ];
    _habits.addAll(samples);

    final now = today;
    final recentDone = <String, List<int>>{
      'habit-water': [0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13],
      'habit-stretch': [0, 1, 2, 3, 4, 5, 7, 8, 9, 11, 12, 13],
      'habit-walk': [1, 2, 4, 5, 6, 8, 9, 11, 13],
      'habit-read': [1, 2, 3, 4, 6, 7, 8, 10, 11, 13],
      'habit-winddown': [1, 2, 4, 5, 6, 8, 9, 10, 12, 13],
    };
    for (final entry in recentDone.entries) {
      for (final offset in entry.value) {
        _markDone(entry.key, addDays(now, -offset));
      }
    }

    final random = Random(330);
    final missChance = <String, double>{
      'habit-water': 0.12,
      'habit-stretch': 0.22,
      'habit-walk': 0.32,
      'habit-read': 0.24,
      'habit-winddown': 0.30,
    };
    for (var offset = 29; offset >= 14; offset--) {
      for (final habit in samples) {
        if (random.nextDouble() > (missChance[habit.id] ?? 0.25)) {
          _markDone(habit.id, addDays(now, -offset));
        }
      }
    }
  }
}
