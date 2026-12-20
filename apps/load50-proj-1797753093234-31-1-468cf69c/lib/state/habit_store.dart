import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => Habit.dayKey(DateTime.now());

  int get total => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isDoneOn(today)).length;

  double get progress => total == 0 ? 0 : completedToday / total;

  bool isDone(Habit habit) => habit.isDoneOn(today);

  void toggle(Habit habit) {
    habit.setDone(today, !habit.isDoneOn(today));
    notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        icon: icon,
        colorValue: color.toARGB32(),
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((item) => item.id == habit.id)) {
      return;
    }
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  int indexOf(Habit habit) => _habits.indexWhere((item) => item.id == habit.id);

  void resetToday() {
    for (final habit in _habits) {
      habit.setDone(today, false);
    }
    notifyListeners();
  }

  List<double> weekProgress() {
    final base = today;
    return List<double>.generate(7, (index) {
      if (_habits.isEmpty) {
        return 0;
      }
      final day = base.subtract(Duration(days: 6 - index));
      final done = _habits.where((habit) => habit.isDoneOn(day)).length;
      return done / _habits.length;
    });
  }

  void _seed() {
    final base = today;
    Set<DateTime> pastDays(int count) => <DateTime>{
          for (var i = 1; i <= count; i++)
            Habit.dayKey(base.subtract(Duration(days: i))),
        };

    _habits.addAll(<Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        icon: Icons.water_drop,
        colorValue: const Color(0xFF2F6FED).toARGB32(),
        completions: pastDays(4),
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        icon: Icons.menu_book,
        colorValue: const Color(0xFF00897B).toARGB32(),
        completions: pastDays(2),
      ),
      Habit(
        id: 'walk',
        name: 'Walk for 20 minutes',
        icon: Icons.directions_walk,
        colorValue: const Color(0xFFE65100).toARGB32(),
        completions: pastDays(6),
      ),
      Habit(
        id: 'breathe',
        name: 'Pause and breathe for 5 minutes',
        icon: Icons.self_improvement,
        colorValue: const Color(0xFF8E24AA).toARGB32(),
      ),
    ]);
  }
}
