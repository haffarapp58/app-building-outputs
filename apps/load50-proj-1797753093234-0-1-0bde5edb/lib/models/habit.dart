import 'package:flutter/material.dart';

import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<String> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void setDone(DateTime day, bool done) {
    if (done) {
      completedDays.add(dayKey(day));
    } else {
      completedDays.remove(dayKey(day));
    }
  }

  void toggle(DateTime day) => setDone(day, !isDone(day));

  int streakOn(DateTime today) {
    DateTime cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    int streak = 0;
    while (isDone(cursor)) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int completionsBetween(DateTime start, DateTime end) {
    int count = 0;
    DateTime cursor = dateOnly(start);
    final DateTime last = dateOnly(end);
    while (!cursor.isAfter(last)) {
      if (isDone(cursor)) {
        count += 1;
      }
      cursor = addDays(cursor, 1);
    }
    return count;
  }
}
