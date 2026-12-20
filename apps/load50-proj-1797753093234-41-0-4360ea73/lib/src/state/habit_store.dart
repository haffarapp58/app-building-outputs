import 'package:flutter/widgets.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get habitCount => _habits.length;

  static DateTime dateOnly(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  static String keyFor(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  bool isDone(Habit habit, DateTime day) =>
      habit.completedDays.contains(keyFor(day));

  int doneCount(DateTime day) {
    return _habits.where((Habit habit) => isDone(habit, day)).length;
  }

  double dayProgress(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(day) / _habits.length;
  }

  bool isPerfect(DateTime day) =>
      _habits.isNotEmpty && doneCount(day) == _habits.length;

  int streakFor(Habit habit, {DateTime? today}) {
    DateTime day = dateOnly(today ?? DateTime.now());
    if (!isDone(habit, day)) {
      day = day.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (isDone(habit, day) && count < 3650) {
      count += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int bestStreak({DateTime? today}) {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = streakFor(habit, today: today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int completionsInLastDays(Habit habit, int days, {DateTime? today}) {
    final DateTime base = dateOnly(today ?? DateTime.now());
    int total = 0;
    for (int offset = 0; offset < days; offset += 1) {
      if (isDone(habit, base.subtract(Duration(days: offset)))) {
        total += 1;
      }
    }
    return total;
  }

  int totalCheckins() {
    int total = 0;
    for (final Habit habit in _habits) {
      total += habit.completedDays.length;
    }
    return total;
  }

  void toggle(Habit habit, DateTime day) {
    final String key = keyFor(day);
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    _habits.add(
      Habit(
        id: 'habit_${DateTime.now().microsecondsSinceEpoch}_${_nextId++}',
        name: name.trim(),
        emoji: emoji,
        colorIndex: colorIndex,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    habit
      ..name = name.trim()
      ..emoji = emoji
      ..colorIndex = colorIndex;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.removeWhere((Habit item) => item.id == habit.id);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = DateTime.now();
    final List<Habit> seeded = <Habit>[
      Habit(
        id: 'habit_water',
        name: 'Drink water',
        emoji: '💧',
        colorIndex: 0,
        createdAt: now.subtract(const Duration(days: 32)),
      ),
      Habit(
        id: 'habit_walk',
        name: 'Morning walk',
        emoji: '🚶',
        colorIndex: 4,
        createdAt: now.subtract(const Duration(days: 21)),
      ),
      Habit(
        id: 'habit_read',
        name: 'Read 10 pages',
        emoji: '📖',
        colorIndex: 1,
        createdAt: now.subtract(const Duration(days: 14)),
      ),
      Habit(
        id: 'habit_meditate',
        name: 'Meditate',
        emoji: '🧘',
        colorIndex: 5,
        createdAt: now.subtract(const Duration(days: 9)),
      ),
    ];

    const List<List<int>> patterns = <List<int>>[
      <int>[1, 2, 3, 4, 5],
      <int>[1, 2, 4, 5],
      <int>[1, 3, 5],
      <int>[2, 4, 6],
    ];

    for (int index = 0; index < seeded.length; index += 1) {
      for (final int offset in patterns[index]) {
        seeded[index].completedDays.add(
              keyFor(now.subtract(Duration(days: offset))),
            );
      }
    }
    _habits.addAll(seeded);
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing above this context.');
    return scope!.notifier!;
  }
}
