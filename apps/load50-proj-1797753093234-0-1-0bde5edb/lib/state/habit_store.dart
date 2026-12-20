import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  DateTime _selectedDay = dateOnly(DateTime.now());
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get selectedDay => _selectedDay;

  bool get isViewingToday => isSameDay(_selectedDay, DateTime.now());

  bool get canGoForward => _selectedDay.isBefore(dateOnly(DateTime.now()));

  bool get hasHabits => _habits.isNotEmpty;

  int get completedCount => completedOn(_selectedDay);

  int get habitCount => _habits.length;

  double get progress => progressOn(_selectedDay);

  bool get allDoneForSelectedDay =>
      _habits.isNotEmpty && completedCount == _habits.length;

  int completedOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isDone(day)).length;

  double progressOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(day) / _habits.length;
  }

  void selectDay(DateTime day) {
    final DateTime next = dateOnly(day);
    final DateTime today = dateOnly(DateTime.now());
    final DateTime clamped = next.isAfter(today) ? today : next;
    if (isSameDay(clamped, _selectedDay)) {
      return;
    }
    _selectedDay = clamped;
    notifyListeners();
  }

  void previousDay() => selectDay(addDays(_selectedDay, -1));

  void nextDay() => selectDay(addDays(_selectedDay, 1));

  void goToToday() => selectDay(DateTime.now());

  void toggleHabit(Habit habit) {
    habit.toggle(_selectedDay);
    notifyListeners();
  }

  void markAllDone() {
    for (final Habit habit in _habits) {
      habit.setDone(_selectedDay, true);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name.trim(),
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.color = color;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime today = dateOnly(DateTime.now());
    final List<Color> palette = <Color>[
      const Color(0xFF00796B),
      const Color(0xFF3949AB),
      const Color(0xFFEF6C00),
      const Color(0xFFC2185B),
    ];

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink water',
        emoji: '💧',
        color: palette[0],
        completedDays: <String>{
          dayKey(addDays(today, -1)),
          dayKey(addDays(today, -2)),
          dayKey(addDays(today, -3)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Morning walk',
        emoji: '🚶',
        color: palette[1],
        completedDays: <String>{
          dayKey(addDays(today, -1)),
          dayKey(addDays(today, -2)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        emoji: '📖',
        color: palette[2],
        completedDays: <String>{
          dayKey(addDays(today, -2)),
          dayKey(addDays(today, -4)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Meditate',
        emoji: '🧘',
        color: palette[3],
      ),
    ]);
  }
}
