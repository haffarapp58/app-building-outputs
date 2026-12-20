import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorValue,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  String name;
  IconData icon;
  int colorValue;
  final Set<DateTime> completions;

  Color get color => Color(colorValue);

  static DateTime dayKey(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool isDoneOn(DateTime date) => completions.contains(dayKey(date));

  void setDone(DateTime date, bool done) {
    final key = dayKey(date);
    if (done) {
      completions.add(key);
    } else {
      completions.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var day = dayKey(today);
    if (!completions.contains(day)) {
      day = dayKey(day.subtract(const Duration(days: 1)));
    }
    var streak = 0;
    while (completions.contains(day)) {
      streak += 1;
      day = dayKey(day.subtract(const Duration(days: 1)));
    }
    return streak;
  }

  int completionsThisWeek(DateTime today) {
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (isDoneOn(today.subtract(Duration(days: i)))) {
        count += 1;
      }
    }
    return count;
  }
}
