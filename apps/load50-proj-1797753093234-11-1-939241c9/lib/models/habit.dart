import 'package:flutter/material.dart';

String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final IconData icon;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));
}
