import 'package:flutter/material.dart';

@immutable
class Habit {
  const Habit({required this.id, required this.title, required this.icon});

  final String id;
  final String title;
  final IconData icon;

  Habit copyWith({String? title, IconData? icon}) {
    return Habit(id: id, title: title ?? this.title, icon: icon ?? this.icon);
  }
}

@immutable
class HabitDraft {
  const HabitDraft({required this.title, required this.icon});

  final String title;
  final IconData icon;
}

@immutable
class DaySnapshot {
  const DaySnapshot({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio {
    if (total == 0) return 0;
    return completed / total;
  }

  bool get isComplete => total > 0 && completed == total;
}
