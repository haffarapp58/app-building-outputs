import 'package:flutter/material.dart';

/// A single habit the user tracks on a day-by-day basis.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<DateTime>? completedDates,
  }) : completedDates = completedDates ?? <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;

  /// Completed days stored as local midnight keys so equality works.
  final Set<DateTime> completedDates;

  static DateTime dayKey(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool isCompletedOn(DateTime day) => completedDates.contains(dayKey(day));

  bool get isDoneToday => isCompletedOn(DateTime.now());

  /// Adds or removes [day] from the completion log.
  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  /// Consecutive completed days ending today (or yesterday when today is
  /// still open), so an unfinished day does not erase an active streak.
  int get streak {
    var day = dayKey(DateTime.now());
    if (!completedDates.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (completedDates.contains(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
