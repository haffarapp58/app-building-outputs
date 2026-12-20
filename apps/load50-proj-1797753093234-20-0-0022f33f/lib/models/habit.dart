import 'package:flutter/material.dart';

@immutable
class HabitIconOption {
  const HabitIconOption({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

const List<HabitIconOption> kHabitIcons = [
  HabitIconOption(
    id: 'stretch',
    label: 'Stretch',
    icon: Icons.self_improvement_rounded,
  ),
  HabitIconOption(
    id: 'water',
    label: 'Water',
    icon: Icons.water_drop_rounded,
  ),
  HabitIconOption(
    id: 'read',
    label: 'Read',
    icon: Icons.menu_book_rounded,
  ),
  HabitIconOption(
    id: 'walk',
    label: 'Walk',
    icon: Icons.directions_walk_rounded,
  ),
  HabitIconOption(
    id: 'sleep',
    label: 'Sleep',
    icon: Icons.bedtime_rounded,
  ),
  HabitIconOption(
    id: 'meal',
    label: 'Meal',
    icon: Icons.restaurant_rounded,
  ),
  HabitIconOption(
    id: 'journal',
    label: 'Journal',
    icon: Icons.edit_note_rounded,
  ),
  HabitIconOption(
    id: 'kindness',
    label: 'Kindness',
    icon: Icons.favorite_rounded,
  ),
];

HabitIconOption habitIconById(String id) {
  for (final option in kHabitIcons) {
    if (option.id == id) {
      return option;
    }
  }
  return kHabitIcons.first;
}

enum HabitPeriod {
  morning('Morning'),
  afternoon('Afternoon'),
  evening('Evening'),
  anytime('Anytime');

  const HabitPeriod(this.label);

  final String label;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.period,
  });

  final String id;
  final String name;
  final HabitIconOption icon;
  final Color color;
  final HabitPeriod period;
}

@immutable
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.icon,
    required this.color,
    required this.period,
  });

  final String name;
  final HabitIconOption icon;
  final Color color;
  final HabitPeriod period;
}

@immutable
class HabitAccentOption {
  const HabitAccentOption({
    required this.id,
    required this.label,
    required this.color,
  });

  final String id;
  final String label;
  final Color color;
}

const List<HabitAccentOption> kHabitAccents = [
  HabitAccentOption(
    id: 'evergreen',
    label: 'Evergreen',
    color: Color(0xFF1F7A5A),
  ),
  HabitAccentOption(
    id: 'ocean',
    label: 'Ocean',
    color: Color(0xFF2D6CDF),
  ),
  HabitAccentOption(
    id: 'tangerine',
    label: 'Tangerine',
    color: Color(0xFFD3651F),
  ),
  HabitAccentOption(
    id: 'berry',
    label: 'Berry',
    color: Color(0xFFA8437A),
  ),
  HabitAccentOption(
    id: 'honey',
    label: 'Honey',
    color: Color(0xFF9A6B00),
  ),
  HabitAccentOption(
    id: 'violet',
    label: 'Violet',
    color: Color(0xFF6A55C9),
  ),
];
