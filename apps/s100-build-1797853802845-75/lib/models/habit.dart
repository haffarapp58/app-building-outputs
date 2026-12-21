import 'package:flutter/material.dart';

class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.emoji,
    required this.color,
  });

  final String id;
  final String title;
  final String emoji;
  final Color color;
}

class HabitColorOption {
  const HabitColorOption(this.name, this.color);

  final String name;
  final Color color;
}

const List<String> habitEmojis = <String>[
  '🧘',
  '🚶',
  '💧',
  '📖',
  '🌙',
  '🏃',
  '🥗',
  '✍️',
  '🎧',
  '☀️',
];

const List<HabitColorOption> habitColorOptions = <HabitColorOption>[
  HabitColorOption('Teal', Color(0xFF00696D)),
  HabitColorOption('Green', Color(0xFF2E7D32)),
  HabitColorOption('Blue', Color(0xFF1565C0)),
  HabitColorOption('Indigo', Color(0xFF3949AB)),
  HabitColorOption('Rose', Color(0xFFAD1457)),
  HabitColorOption('Amber', Color(0xFF8D4E00)),
];
