import 'package:flutter/foundation.dart';

import '../models/habit.dart';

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

  double get fraction => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seedStarterHabits();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get habitCount => _habits.length;

  DateTime get today {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  void _seedStarterHabits() {
    const starters = [
      (title: 'Take a slow breath', icon: HabitIcon.breathe),
      (title: 'Step outside', icon: HabitIcon.outside),
      (title: 'Tidy one thing', icon: HabitIcon.tidy),
      (title: 'Write one line', icon: HabitIcon.journal),
      (title: 'Put your phone down', icon: HabitIcon.pause),
    ];
    for (final starter in starters) {
      _habits.add(
        Habit(
          id: 'habit-${_nextId++}',
          title: starter.title,
          icon: starter.icon,
          minutes: 1,
        ),
      );
    }
  }

  void addHabit({
    required String title,
    required HabitIcon icon,
    required int minutes,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        title: cleanTitle,
        icon: icon,
        minutes: minutes,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String title,
    required HabitIcon icon,
    required int minutes,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    final cleanTitle = title.trim();
    if (index == -1 || cleanTitle.isEmpty) return;
    _habits[index] = _habits[index].copyWith(
      title: cleanTitle,
      icon: icon,
      minutes: minutes,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final removed = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != removed) notifyListeners();
  }

  bool toggleHabit(String id, {DateTime? onDate}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return false;
    final habit = _habits[index];
    final key = dateKey(onDate ?? today);
    final nextCompleted = {...habit.completedDays};
    final isNowDone = !nextCompleted.contains(key);
    if (isNowDone) {
      nextCompleted.add(key);
    } else {
      nextCompleted.remove(key);
    }
    _habits[index] = habit.copyWith(completedDays: nextCompleted);
    notifyListeners();
    return isNowDone;
  }

  int completedCountOn(DateTime date) {
    return _habits.where((habit) => habit.isCompletedOn(date)).length;
  }

  double completionOn(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedCountOn(date) / _habits.length;
  }

  int currentStreak(Habit habit) {
    var cursor = today;
    if (!habit.isCompletedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (habit.isCompletedOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int longestStreak(Habit habit) {
    if (habit.completedDays.isEmpty) return 0;
    final dates = habit.completedDays.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      final previous = DateTime.utc(
        dates[i - 1].year,
        dates[i - 1].month,
        dates[i - 1].day,
      );
      final current = DateTime.utc(
        dates[i].year,
        dates[i].month,
        dates[i].day,
      );
      if (current.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
    }
    return best;
  }

  int completionsInLastDays(Habit habit, int days) {
    final end = today;
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      final date = DateTime(end.year, end.month, end.day - offset);
      if (habit.isCompletedOn(date)) count++;
    }
    return count;
  }

  List<DaySummary> lastDays(int days) {
    final end = today;
    return List.generate(days, (index) {
      final date = DateTime(end.year, end.month, end.day - (days - 1 - index));
      return DaySummary(
        date: date,
        completed: completedCountOn(date),
        total: habitCount,
      );
    });
  }

  double get weeklyRate {
    final days = lastDays(7);
    final possible = habitCount * days.length;
    if (possible == 0) return 0;
    final completed = days.fold<int>(
      0,
      (sum, day) => sum + day.completed,
    );
    return completed / possible;
  }
}
