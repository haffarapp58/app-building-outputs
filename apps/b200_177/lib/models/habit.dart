import 'package:flutter/material.dart';

String habitDateKey(DateTime date) {
  final local = date.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$day';
}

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

  bool isCompletedOn(DateTime date) {
    return completedDays.contains(habitDateKey(date));
  }

  void toggleOn(DateTime date) {
    final key = habitDateKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int get totalCompletions => completedDays.length;

  int currentStreak({DateTime? now}) {
    final today = now ?? DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isCompletedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }
}
