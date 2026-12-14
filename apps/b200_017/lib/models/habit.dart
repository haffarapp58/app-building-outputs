import 'package:flutter/material.dart';

/// Returns a stable yyyy-mm-dd key for a calendar day.
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// A single habit that can be checked off on any calendar day.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String icon;
  final Color color;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  void toggle(DateTime date) {
    final key = dateKey(date);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  /// Consecutive completed days ending on [today] (or yesterday if today is
  /// still unchecked).
  int currentStreak(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
