import 'package:flutter/material.dart';

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final DateTime createdAt;

  Habit copyWith({String? name, IconData? icon, Color? color}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt,
    );
  }
}

class DayProgress {
  const DayProgress({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}
