import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalCount => _habits.length;

  DateTime get today {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get completedToday =>
      _habits.where((Habit habit) => habit.isDone(today)).length;

  double get progress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  void seed() {
    if (_habits.isNotEmpty) {
      return;
    }
    final DateTime now = DateTime.now();
    String day(int offset) =>
        Habit.keyFor(DateTime(now.year, now.month, now.day - offset));

    _habits.addAll(<Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        pastDays: <int>[0, 1, 2, 3, 4, 5, 6].map(day),
      ),
      Habit(
        id: 'exercise',
        name: 'Exercise for 30 minutes',
        emoji: '🏃',
        pastDays: <int>[0, 1, 2, 4, 6].map(day),
      ),
      Habit(
        id: 'read',
        name: 'Read 20 pages',
        emoji: '📚',
        pastDays: <int>[2, 3, 5].map(day),
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 10 minutes',
        emoji: '🧘',
        pastDays: <int>[1, 4].map(day),
      ),
    ]);
    notifyListeners();
  }

  Habit? addHabit(String name, String emoji) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final Habit habit = Habit(
      id: 'h${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void toggleHabit(Habit habit, [DateTime? day]) {
    habit.toggle(day ?? today);
    notifyListeners();
  }

  int indexOf(Habit habit) => _habits.indexOf(habit);

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) {
      return;
    }
    final int target = index.clamp(0, _habits.length);
    _habits.insert(target, habit);
    notifyListeners();
  }
}
