import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DaySummary {
  const DaySummary({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class DeletedHabit {
  const DeletedHabit({
    required this.habit,
    required this.index,
    required this.completionKeys,
  });

  final Habit habit;
  final int index;
  final Set<String> completionKeys;
}

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  bool _loading = true;
  bool _disposed = false;
  int _idCounter = 0;

  bool get isLoading => _loading;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;

  Future<void> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_disposed) {
      return;
    }
    if (_habits.isEmpty) {
      _seed();
    }
    _loading = false;
    _notify();
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        colorIndex: 1,
        createdAt: addDays(today, -46),
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 20 pages',
        emoji: '📚',
        colorIndex: 2,
        createdAt: addDays(today, -33),
      ),
      Habit(
        id: 'seed-walk',
        name: 'Walk 10 minutes',
        emoji: '🚶',
        colorIndex: 0,
        createdAt: addDays(today, -24),
      ),
      Habit(
        id: 'seed-meditate',
        name: 'Meditate',
        emoji: '🧘',
        colorIndex: 3,
        createdAt: addDays(today, -17),
      ),
    ]);

    for (var offset = 0; offset < 30; offset++) {
      final day = addDays(today, -offset);
      if (offset <= 11) {
        _mark('seed-water', day);
      }
      if (offset >= 1 && offset <= 4) {
        _mark('seed-read', day);
      }
      if (offset >= 2 && offset % 2 == 0) {
        _mark('seed-walk', day);
      }
      if (offset % 3 != 0) {
        _mark('seed-meditate', day);
      }
    }
  }

  void _mark(String habitId, DateTime day) {
    _completions.putIfAbsent(dateKey(day), () => <String>{}).add(habitId);
  }

  bool isDone(String habitId, DateTime day) {
    final set = _completions[dateKey(day)];
    return set != null && set.contains(habitId);
  }

  Set<String> doneOn(DateTime day) {
    final set = _completions[dateKey(day)];
    if (set == null) {
      return const <String>{};
    }
    return Set<String>.unmodifiable(set);
  }

  int completedOn(DateTime day) {
    final done = doneOn(day);
    return _habits.where((habit) => done.contains(habit.id)).length;
  }

  double progressOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(day) / _habits.length;
  }

  void toggle(Habit habit, DateTime day) {
    final key = dateKey(day);
    final set = _completions.putIfAbsent(key, () => <String>{});
    if (set.contains(habit.id)) {
      set.remove(habit.id);
      if (set.isEmpty) {
        _completions.remove(key);
      }
    } else {
      set.add(habit.id);
    }
    _notify();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
      name: name.trim(),
      emoji: emoji,
      colorIndex: colorIndex,
      createdAt: dateOnly(DateTime.now()),
    );
    _habits.add(habit);
    _notify();
    return habit;
  }

  DeletedHabit removeHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index >= 0) {
      _habits.removeAt(index);
    }
    final keys = <String>{};
    for (final entry in _completions.entries) {
      if (entry.value.remove(habit.id)) {
        keys.add(entry.key);
      }
    }
    _completions.removeWhere((key, value) => value.isEmpty);
    _notify();
    return DeletedHabit(
      habit: habit,
      index: index < 0 ? _habits.length : index,
      completionKeys: keys,
    );
  }

  void restoreHabit(DeletedHabit deleted) {
    final index = deleted.index.clamp(0, _habits.length).toInt();
    _habits.insert(index, deleted.habit);
    for (final key in deleted.completionKeys) {
      _completions.putIfAbsent(key, () => <String>{}).add(deleted.habit.id);
    }
    _notify();
  }

  int currentStreak(Habit habit) {
    final today = dateOnly(DateTime.now());
    var cursor = isDone(habit.id, today) ? today : addDays(today, -1);
    var count = 0;
    while (count < 4000 && isDone(habit.id, cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int bestStreak(Habit habit) {
    final today = dateOnly(DateTime.now());
    var cursor = dateOnly(habit.createdAt);
    var best = 0;
    var run = 0;
    while (!cursor.isAfter(today)) {
      if (isDone(habit.id, cursor)) {
        run++;
        if (run > best) {
          best = run;
        }
      } else {
        run = 0;
      }
      cursor = addDays(cursor, 1);
    }
    return best;
  }

  int bestStreakOverall() {
    var best = 0;
    for (final habit in _habits) {
      final value = bestStreak(habit);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  int totalCompletions(Habit habit) {
    var total = 0;
    for (final set in _completions.values) {
      if (set.contains(habit.id)) {
        total++;
      }
    }
    return total;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += totalCompletions(habit);
    }
    return total;
  }

  double weekRatio(Habit habit) {
    final today = dateOnly(DateTime.now());
    var done = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (isDone(habit.id, addDays(today, -offset))) {
        done++;
      }
    }
    return done / 7;
  }

  double get weeklyAverage {
    final today = dateOnly(DateTime.now());
    if (_habits.isEmpty) {
      return 0;
    }
    var sum = 0.0;
    for (var offset = 0; offset < 7; offset++) {
      sum += progressOn(addDays(today, -offset));
    }
    return sum / 7;
  }

  List<DaySummary> recentDays(int count) {
    final today = dateOnly(DateTime.now());
    return <DaySummary>[
      for (var offset = count - 1; offset >= 0; offset--)
        DaySummary(
          day: addDays(today, -offset),
          completed: completedOn(addDays(today, -offset)),
          total: _habits.length,
        ),
    ];
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
