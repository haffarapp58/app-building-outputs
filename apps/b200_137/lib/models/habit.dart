import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));

  bool get isCompletedToday => isCompletedOn(DateTime.now());

  void toggleToday() {
    final String key = dayKey(DateTime.now());
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  void clearDay(DateTime day) => completedDays.remove(dayKey(day));

  int get currentStreak => streak(DateTime.now());

  int streak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isCompletedOn(day)) {
      count += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  static String dayKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
}

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String name;
  final String emoji;
  final Color color;
}
