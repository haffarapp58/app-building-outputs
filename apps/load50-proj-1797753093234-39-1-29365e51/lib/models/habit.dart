import 'package:flutter/foundation.dart' show immutable;

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required Set<int> weekdays,
    required DateTime createdAt,
  })  : weekdays = Set.unmodifiable(weekdays),
        createdAt = DateTime(createdAt.year, createdAt.month, createdAt.day);

  final String id;
  final String name;
  final String emoji;
  final int colorValue;

  /// Weekdays the habit is scheduled on, using [DateTime.weekday] values
  /// (1 = Monday through 7 = Sunday).
  final Set<int> weekdays;
  final DateTime createdAt;

  bool isScheduledOn(DateTime day) => weekdays.contains(day.weekday);

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorValue,
    Set<int>? weekdays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      weekdays: weekdays ?? this.weekdays,
      createdAt: createdAt,
    );
  }
}

@immutable
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.weekdays,
  });

  final String name;
  final String emoji;
  final int colorValue;
  final Set<int> weekdays;
}

@immutable
class HabitEmojiOption {
  const HabitEmojiOption(this.emoji, this.label);

  final String emoji;
  final String label;
}

const List<HabitEmojiOption> habitEmojiOptions = [
  HabitEmojiOption('💧', 'Water'),
  HabitEmojiOption('📖', 'Reading'),
  HabitEmojiOption('🏃', 'Running'),
  HabitEmojiOption('🧘', 'Meditation'),
  HabitEmojiOption('🌙', 'Sleep'),
  HabitEmojiOption('🥗', 'Healthy eating'),
  HabitEmojiOption('✍️', 'Journaling'),
  HabitEmojiOption('🎸', 'Music'),
  HabitEmojiOption('🧹', 'Tidying up'),
  HabitEmojiOption('☀️', 'Morning routine'),
  HabitEmojiOption('💪', 'Strength'),
  HabitEmojiOption('🧠', 'Learning'),
  HabitEmojiOption('🎨', 'Creativity'),
  HabitEmojiOption('🚶', 'Walking'),
  HabitEmojiOption('🪥', 'Teeth'),
  HabitEmojiOption('🙏', 'Gratitude'),
];

const List<int> habitAccentValues = [
  0xFF2563EB,
  0xFF0D9488,
  0xFF16A34A,
  0xFFD97706,
  0xFFEA580C,
  0xFFE11D48,
  0xFF7C3AED,
  0xFF0891B2,
];

const List<String> habitAccentNames = [
  'Blue',
  'Teal',
  'Green',
  'Amber',
  'Orange',
  'Rose',
  'Violet',
  'Cyan',
];
