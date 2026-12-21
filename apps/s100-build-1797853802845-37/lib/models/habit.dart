import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.icon,
    Iterable<String>? completedDays,
  }) : completedDays = {...?completedDays};

  final String id;
  String title;
  IconData icon;
  final Set<String> completedDays;

  int get totalCompletions => completedDays.length;
}

class HabitIcon {
  const HabitIcon(this.label, this.icon);

  final String label;
  final IconData icon;
}

const List<HabitIcon> habitIconChoices = [
  HabitIcon('Water', Icons.water_drop_rounded),
  HabitIcon('Walk', Icons.directions_walk_rounded),
  HabitIcon('Read', Icons.menu_book_rounded),
  HabitIcon('Calm', Icons.self_improvement_rounded),
  HabitIcon('Sleep', Icons.bedtime_rounded),
  HabitIcon('Move', Icons.fitness_center_rounded),
  HabitIcon('Journal', Icons.edit_note_rounded),
  HabitIcon('Focus', Icons.center_focus_strong_rounded),
];
