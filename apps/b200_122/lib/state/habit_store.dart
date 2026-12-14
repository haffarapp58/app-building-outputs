import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _habits.addAll([
      Habit(id: 'h1', name: 'Drink water', emoji: '💧'),
      Habit(id: 'h2', name: 'Read 10 pages', emoji: '📚'),
      Habit(id: 'h3', name: 'Move for 20 minutes', emoji: '🏃'),
    ]);
  }

  final List<Habit> _habits = [];
  int _nextId = 4;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalToday => _habits.length;

  int get completedToday => _habits.where((habit) => habit.isDoneToday).length;

  double get todayProgress => _habits.isEmpty ? 0 : completedToday / totalToday;

  bool get allDone => _habits.isNotEmpty && completedToday == totalToday;

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(Habit(id: 'h${_nextId++}', name: trimmed, emoji: emoji));
    notifyListeners();
  }

  void toggleHabit(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggleOn(DateTime.now());
        notifyListeners();
        return;
      }
    }
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }
}
