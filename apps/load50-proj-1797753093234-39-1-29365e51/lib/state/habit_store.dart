import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class RemovedHabit {
  const RemovedHabit({
    required this.habit,
    required this.index,
    required this.completions,
  });

  final Habit habit;
  final int index;
  final Set<String>? completions;
}

class DaySummary {
  const DaySummary({
    required this.date,
    required this.done,
    required this.scheduled,
  });

  final DateTime date;
  final int done;
  final int scheduled;

  double get ratio => scheduled == 0 ? 0 : done / scheduled;

  bool get isComplete => scheduled > 0 && done == scheduled;
}

class HabitSummary {
  const HabitSummary({required this.done, required this.scheduled});

  final int done;
  final int scheduled;

  double get ratio => scheduled == 0 ? 0 : done / scheduled;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? now}) : _now = now ?? DateTime.now {
    _seedSampleHabits();
  }

  final DateTime Function() _now;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _idCounter = 0;

  DateTime get today => dateOnly(_now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  List<Habit> scheduledFor(DateTime day) {
    final target = dateOnly(day);
    return _habits
        .where(
          (habit) =>
              habit.isScheduledOn(target) &&
              !dateOnly(habit.createdAt).isAfter(target),
        )
        .toList(growable: false);
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool isDone(String habitId, DateTime day) =>
      _completions[habitId]?.contains(dateKey(day)) ?? false;

  int doneCount(DateTime day) {
    final target = dateOnly(day);
    return scheduledFor(target).where((habit) => isDone(habit.id, target)).length;
  }

  int scheduledCount(DateTime day) => scheduledFor(day).length;

  double progressFor(DateTime day) {
    final total = scheduledCount(day);
    if (total == 0) return 0;
    return doneCount(day) / total;
  }

  bool toggle(String habitId, DateTime day) {
    if (habitById(habitId) == null) return false;
    final key = dateKey(day);
    final records = _completions.putIfAbsent(habitId, () => <String>{});
    final nowDone = !records.contains(key);
    if (nowDone) {
      records.add(key);
    } else {
      records.remove(key);
    }
    notifyListeners();
    return nowDone;
  }

  Habit addHabit(HabitDraft draft) {
    final habit = Habit(
      id: 'habit_${_idCounter++}_${_now().microsecondsSinceEpoch}',
      name: draft.name,
      emoji: draft.emoji,
      colorValue: draft.colorValue,
      weekdays: draft.weekdays,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  bool updateHabit(String id, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return false;
    _habits[index] = _habits[index].copyWith(
      name: draft.name,
      emoji: draft.emoji,
      colorValue: draft.colorValue,
      weekdays: draft.weekdays,
    );
    notifyListeners();
    return true;
  }

  RemovedHabit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final habit = _habits.removeAt(index);
    final records = _completions.remove(id);
    notifyListeners();
    return RemovedHabit(
      habit: habit,
      index: index,
      completions: records == null ? null : Set<String>.of(records),
    );
  }

  void restoreHabit(RemovedHabit removed) {
    final index = removed.index.clamp(0, _habits.length);
    _habits.insert(index, removed.habit);
    final records = removed.completions;
    if (records != null) {
      _completions[removed.habit.id] = Set<String>.of(records);
    }
    notifyListeners();
  }

  int currentStreak(Habit habit, {DateTime? asOf}) {
    final end = dateOnly(asOf ?? today);
    final created = dateOnly(habit.createdAt);
    var cursor = end;
    // A habit that is still open today does not break the streak yet.
    if (habit.isScheduledOn(cursor) && !isDone(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    var guard = 0;
    while (!cursor.isBefore(created) && guard < 3660) {
      if (habit.isScheduledOn(cursor)) {
        if (isDone(habit.id, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
      guard++;
    }
    return streak;
  }

  int bestStreak(Habit habit, {DateTime? asOf}) {
    final end = dateOnly(asOf ?? today);
    final created = dateOnly(habit.createdAt);
    var best = 0;
    var run = 0;
    var cursor = created;
    var guard = 0;
    while (!cursor.isAfter(end) && guard < 3660) {
      if (habit.isScheduledOn(cursor)) {
        if (isDone(habit.id, cursor)) {
          run++;
          if (run > best) best = run;
        } else if (!cursor.isAtSameMomentAs(end)) {
          run = 0;
        }
      }
      cursor = addDays(cursor, 1);
      guard++;
    }
    return best;
  }

  HabitSummary habitSummary(Habit habit, {int days = 7, DateTime? asOf}) {
    final end = dateOnly(asOf ?? today);
    final created = dateOnly(habit.createdAt);
    var done = 0;
    var scheduled = 0;
    for (var i = days - 1; i >= 0; i--) {
      final day = addDays(end, -i);
      if (day.isBefore(created) || !habit.isScheduledOn(day)) continue;
      scheduled++;
      if (isDone(habit.id, day)) done++;
    }
    return HabitSummary(done: done, scheduled: scheduled);
  }

  List<DaySummary> recentDays({int days = 7, DateTime? asOf}) {
    final end = dateOnly(asOf ?? today);
    return List<DaySummary>.generate(days, (index) {
      final day = addDays(end, -(days - 1 - index));
      final scheduled = scheduledFor(day);
      final done = scheduled.where((habit) => isDone(habit.id, day)).length;
      return DaySummary(date: day, done: done, scheduled: scheduled.length);
    });
  }

  int perfectDays({int withinDays = 30}) {
    final end = today;
    var count = 0;
    for (var i = 0; i < withinDays; i++) {
      final day = addDays(end, -i);
      final scheduled = scheduledFor(day);
      if (scheduled.isNotEmpty &&
          scheduled.every((habit) => isDone(habit.id, day))) {
        count++;
      }
    }
    return count;
  }

  Habit? habitWithBestStreak() {
    Habit? best;
    var bestValue = 0;
    for (final habit in _habits) {
      final value = bestStreak(habit);
      if (value > bestValue) {
        bestValue = value;
        best = habit;
      }
    }
    return best;
  }

  void _seedSampleHabits() {
    final start = today;
    final created = addDays(start, -24);
    final samples = <({String name, String emoji, int color, Set<int> days})>[
      (
        name: 'Drink water',
        emoji: '💧',
        color: 0xFF0891B2,
        days: {1, 2, 3, 4, 5, 6, 7},
      ),
      (
        name: 'Read 10 pages',
        emoji: '📖',
        color: 0xFF7C3AED,
        days: {1, 2, 3, 4, 5, 6, 7},
      ),
      (
        name: 'Morning walk',
        emoji: '🚶',
        color: 0xFF16A34A,
        days: {1, 2, 3, 4, 5},
      ),
      (
        name: 'Meditate',
        emoji: '🧘',
        color: 0xFF0D9488,
        days: {1, 2, 3, 4, 5, 6, 7},
      ),
      (
        name: 'Lights out by 11',
        emoji: '🌙',
        color: 0xFF2563EB,
        days: {1, 2, 3, 4, 5, 6, 7},
      ),
    ];

    for (var i = 0; i < samples.length; i++) {
      final sample = samples[i];
      final habit = Habit(
        id: 'sample_$i',
        name: sample.name,
        emoji: sample.emoji,
        colorValue: sample.color,
        weekdays: sample.days,
        createdAt: created,
      );
      _habits.add(habit);

      // A gentle, deterministic pattern of past check-ins so the progress
      // view has something meaningful to show. Today starts unchecked.
      final records = <String>{};
      for (var daysAgo = 1; daysAgo <= 20; daysAgo++) {
        final day = addDays(start, -daysAgo);
        if (!habit.isScheduledOn(day)) continue;
        if ((daysAgo + i) % 6 == 0) continue;
        records.add(dateKey(day));
      }
      _completions[habit.id] = records;
    }
    _idCounter = samples.length;
  }
}
