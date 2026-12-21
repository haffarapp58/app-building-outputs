import 'package:flutter/material.dart';

class HabitIconChoice {
  const HabitIconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

const habitIconChoices = <HabitIconChoice>[
  HabitIconChoice(Icons.self_improvement, 'Breathe'),
  HabitIconChoice(Icons.water_drop_outlined, 'Water'),
  HabitIconChoice(Icons.menu_book_outlined, 'Read'),
  HabitIconChoice(Icons.directions_walk, 'Walk'),
  HabitIconChoice(Icons.bedtime_outlined, 'Sleep'),
  HabitIconChoice(Icons.fitness_center, 'Move'),
  HabitIconChoice(Icons.edit_note, 'Journal'),
  HabitIconChoice(Icons.spa_outlined, 'Unwind'),
];

const habitColorChoices = <int>[
  0xFF00695C,
  0xFF3949AB,
  0xFF2E7D32,
  0xFFEF6C00,
  0xFFAD1457,
  0xFF5D4037,
];

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorValue,
    required this.createdAt,
  });

  final String id;
  final String name;
  final IconData icon;
  final int colorValue;
  final DateTime createdAt;
}
