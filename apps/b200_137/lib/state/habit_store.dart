import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() : _habits = _seed() {
    _nextId = _habits.length;
  }

  final List<Habit> _habits;
  late int _nextId;

  DateTime get today => DateTime.now();

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get completedToday =>
      _habits.where((Habit habit) => habit.isCompletedOn(today)).length;

  double get progress => total == 0 ? 0 : completedToday / total;

  bool get allDone => total > 0 && completedToday == total;

  Habit? habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void toggleHabit(String id) {
    habitById(id)?.toggleToday();
    notifyListeners();
  }

  void addHabit(HabitDraft draft) {
    _nextId += 1;
    _habits.add(
      Habit(
        id: 'h$_nextId',
        name: draft.name,
        emoji: draft.emoji,
        color: draft.color,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    notifyListeners();
  }

  void resetToday() {
    final DateTime now = today;
    for (final Habit habit in _habits) {
      habit.clearDay(now);
    }
    notifyListeners();
  }

  static List<Habit> _seed() {
    return <Habit>[
      Habit(
        id: 'h1',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: const Color(0xFF0EA5E9),
        completedDays: _previousDays(3),
      ),
      Habit(
        id: 'h2',
        name: 'Move for 30 minutes',
        emoji: '🏃',
        color: const Color(0xFFF97316),
        completedDays: _previousDays(1),
      ),
      Habit(
        id: 'h3',
        name: 'Read 10 pages',
        emoji: '📚',
        color: const Color(0xFF8B5CF6),
        completedDays: _previousDays(2),
      ),
      Habit(
        id: 'h4',
        name: '10 minutes of mindfulness',
        emoji: '🧘',
        color: const Color(0xFF10B981),
        completedDays: _previousDays(0),
      ),
    ];
  }

  static Set<String> _previousDays(int count) {
    final DateTime now = DateTime.now();
    final Set<String> days = <String>{};
    for (var i = 1; i <= count; i++) {
      days.add(Habit.dayKey(now.subtract(Duration(days: i))));
    }
    return days;
  }
}
