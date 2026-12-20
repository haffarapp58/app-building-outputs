import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<DateTime> completions;

  static DateTime dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime previousDay(DateTime day) =>
      DateTime(day.year, day.month, day.day - 1);

  bool isDone(DateTime date) => completions.contains(dayOf(date));

  bool toggle(DateTime date) {
    final day = dayOf(date);
    if (completions.remove(day)) {
      return false;
    }
    completions.add(day);
    return true;
  }

  int streak(DateTime today) {
    final start = dayOf(today);
    var cursor = isDone(start) ? start : previousDay(start);
    var count = 0;
    while (completions.contains(cursor)) {
      count += 1;
      cursor = previousDay(cursor);
    }
    return count;
  }

  int completionsInLastDays(DateTime today, int days) {
    final start = dayOf(today);
    var count = 0;
    var cursor = start;
    for (var i = 0; i < days; i += 1) {
      if (completions.contains(cursor)) {
        count += 1;
      }
      cursor = previousDay(cursor);
    }
    return count;
  }

  bool doneOn(DateTime day) => completions.contains(dayOf(day));
}
