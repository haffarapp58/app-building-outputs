import 'package:flutter/foundation.dart';

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = <String>{...?completedDays};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> completedDays;

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  int get totalCompletions => completedDays.length;

  int currentStreak(DateTime today) {
    final start = isCompletedOn(today)
        ? today
        : today.subtract(const Duration(days: 1));
    var cursor = DateTime(start.year, start.month, start.day);
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak() {
    if (completedDays.isEmpty) {
      return 0;
    }
    final days = completedDays
        .map(_parseDayKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      if (previous != null && day.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = day;
    }
    return best;
  }

  Habit copyWith({
    String? name,
    String? emoji,
    Set<String>? completedDays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      createdAt: createdAt,
      completedDays: completedDays ?? this.completedDays,
    );
  }

  Habit toggledOn(DateTime date) {
    final next = <String>{...completedDays};
    final key = dayKey(date);
    if (!next.remove(key)) {
      next.add(key);
    }
    return copyWith(completedDays: next);
  }

  static DateTime? _parseDayKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      return null;
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    return DateTime(year, month, day);
  }
}
