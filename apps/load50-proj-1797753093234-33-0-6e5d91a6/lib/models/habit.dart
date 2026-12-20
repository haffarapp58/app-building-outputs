import 'package:flutter/material.dart';

enum DayPart { morning, afternoon, evening, anytime }

extension DayPartX on DayPart {
  String get label => switch (this) {
    DayPart.morning => 'Morning',
    DayPart.afternoon => 'Afternoon',
    DayPart.evening => 'Evening',
    DayPart.anytime => 'Anytime',
  };

  IconData get icon => switch (this) {
    DayPart.morning => Icons.wb_twilight_rounded,
    DayPart.afternoon => Icons.wb_sunny_rounded,
    DayPart.evening => Icons.bedtime_rounded,
    DayPart.anytime => Icons.auto_awesome_rounded,
  };
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.emoji,
    required this.colorValue,
    required this.dayPart,
  });

  final String id;
  final String title;
  final String emoji;
  final int colorValue;
  final DayPart dayPart;

  Color get color => Color(colorValue);

  Habit copyWith({
    String? title,
    String? emoji,
    int? colorValue,
    DayPart? dayPart,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      dayPart: dayPart ?? this.dayPart,
    );
  }
}

@immutable
class HabitDraft {
  const HabitDraft({
    required this.title,
    required this.emoji,
    required this.colorValue,
    required this.dayPart,
  });

  final String title;
  final String emoji;
  final int colorValue;
  final DayPart dayPart;

  Habit toHabit(String id) {
    return Habit(
      id: id,
      title: title,
      emoji: emoji,
      colorValue: colorValue,
      dayPart: dayPart,
    );
  }
}

@immutable
class HabitColorOption {
  const HabitColorOption(this.value, this.label);

  final int value;
  final String label;

  Color get color => Color(value);
}

const habitColorOptions = <HabitColorOption>[
  HabitColorOption(0xFF00796B, 'Teal'),
  HabitColorOption(0xFF1565C0, 'Blue'),
  HabitColorOption(0xFF5E35B1, 'Violet'),
  HabitColorOption(0xFFC2185B, 'Berry'),
  HabitColorOption(0xFFE65100, 'Orange'),
];

@immutable
class HabitEmojiOption {
  const HabitEmojiOption(this.emoji, this.label);

  final String emoji;
  final String label;
}

const habitEmojiOptions = <HabitEmojiOption>[
  HabitEmojiOption('💧', 'Hydrate'),
  HabitEmojiOption('🧘', 'Meditate'),
  HabitEmojiOption('🚶', 'Walk'),
  HabitEmojiOption('📖', 'Read'),
  HabitEmojiOption('🌙', 'Wind down'),
  HabitEmojiOption('🏃', 'Run'),
  HabitEmojiOption('🥗', 'Eat well'),
  HabitEmojiOption('💪', 'Strength'),
  HabitEmojiOption('🧹', 'Tidy up'),
  HabitEmojiOption('✍️', 'Journal'),
  HabitEmojiOption('🎸', 'Practice'),
  HabitEmojiOption('🧠', 'Learn'),
  HabitEmojiOption('☀️', 'Get sunlight'),
  HabitEmojiOption('💤', 'Sleep early'),
  HabitEmojiOption('🎯', 'Focus'),
  HabitEmojiOption('🤝', 'Connect'),
  HabitEmojiOption('🪴', 'Tend plants'),
  HabitEmojiOption('🦷', 'Floss'),
];
