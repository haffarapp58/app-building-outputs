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
        DayPart.afternoon => Icons.wb_sunny_outlined,
        DayPart.evening => Icons.nights_stay_rounded,
        DayPart.anytime => Icons.schedule_rounded,
      };
}

enum RepeatRule { daily, weekdays, custom }

extension RepeatRuleX on RepeatRule {
  String get label => switch (this) {
        RepeatRule.daily => 'Every day',
        RepeatRule.weekdays => 'Weekdays',
        RepeatRule.custom => 'Custom',
      };
}

const List<({String emoji, String label})> habitEmojiOptions = [
  (emoji: '💧', label: 'Drink water'),
  (emoji: '🏃', label: 'Move your body'),
  (emoji: '🧘', label: 'Be mindful'),
  (emoji: '📖', label: 'Read'),
  (emoji: '🌱', label: 'Grow something'),
  (emoji: '🥗', label: 'Eat well'),
  (emoji: '🌙', label: 'Wind down'),
  (emoji: '✍️', label: 'Write'),
  (emoji: '🧹', label: 'Tidy up'),
  (emoji: '💊', label: 'Vitamins'),
];

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.dayPart,
    required this.repeatRule,
    required this.customWeekdays,
    required this.createdAt,
    this.archived = false,
  });

  final String id;
  final String name;
  final String emoji;
  final DayPart dayPart;
  final RepeatRule repeatRule;
  final Set<int> customWeekdays;
  final DateTime createdAt;
  final bool archived;

  bool isScheduledOn(DateTime date) {
    if (archived) return false;
    final weekday = date.weekday;
    return switch (repeatRule) {
      RepeatRule.daily => true,
      RepeatRule.weekdays =>
        weekday >= DateTime.monday && weekday <= DateTime.friday,
      RepeatRule.custom => customWeekdays.contains(weekday),
    };
  }

  String get scheduleLabel {
    switch (repeatRule) {
      case RepeatRule.daily:
        return 'Every day';
      case RepeatRule.weekdays:
        return 'Weekdays';
      case RepeatRule.custom:
        if (customWeekdays.isEmpty) return 'No days selected';
        if (customWeekdays.length == 7) return 'Every day';
        if (customWeekdays.length == 5 &&
            customWeekdays.containsAll(const {1, 2, 3, 4, 5})) {
          return 'Weekdays';
        }
        final ordered = customWeekdays.toList()..sort();
        return ordered
            .map((day) => const [
                  'Mon',
                  'Tue',
                  'Wed',
                  'Thu',
                  'Fri',
                  'Sat',
                  'Sun',
                ][day - 1])
            .join(', ');
    }
  }

  Habit copyWith({
    String? name,
    String? emoji,
    DayPart? dayPart,
    RepeatRule? repeatRule,
    Set<int>? customWeekdays,
    bool? archived,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      dayPart: dayPart ?? this.dayPart,
      repeatRule: repeatRule ?? this.repeatRule,
      customWeekdays: customWeekdays ?? this.customWeekdays,
      createdAt: createdAt,
      archived: archived ?? this.archived,
    );
  }
}

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.dayPart,
    required this.repeatRule,
    required this.customWeekdays,
  });

  final String name;
  final String emoji;
  final DayPart dayPart;
  final RepeatRule repeatRule;
  final Set<int> customWeekdays;
}
