import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.scheduled,
    required this.isFuture,
  });

  final DateTime date;
  final int completed;
  final int scheduled;
  final bool isFuture;

  double get ratio {
    if (isFuture || scheduled == 0) return 0;
    return (completed / scheduled).clamp(0.0, 1.0);
  }

  bool get isPerfect => !isFuture && scheduled > 0 && completed == scheduled;
}

class WeekSummary {
  const WeekSummary({
    required this.start,
    required this.days,
    required this.completed,
    required this.scheduled,
    required this.perfectDays,
  });

  final DateTime start;
  final List<DayProgress> days;
  final int completed;
  final int scheduled;
  final int perfectDays;

  DateTime get end => addDays(start, 6);

  double get ratio {
    if (scheduled == 0) return 0;
    return (completed / scheduled).clamp(0.0, 1.0);
  }
}

class DeletedHabit {
  const DeletedHabit({
    required this.habit,
    required this.completedDates,
    required this.index,
  });

  final Habit habit;
  final Set<String> completedDates;
  final int index;
}

class HabitStore extends ChangeNotifier {
  HabitStore({
    List<Habit> habits = const [],
    Map<String, Set<String>> completions = const {},
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        _habits = List<Habit>.from(habits),
        _completions = {
          for (final entry in completions.entries)
            entry.key: Set<String>.from(entry.value),
        };

  factory HabitStore.seeded({DateTime Function()? clock}) {
    final now = (clock ?? DateTime.now)();
    final today = dateOnly(now);

    final habits = <Habit>[
      Habit(
        id: 'habit-water',
        name: 'Drink water',
        emoji: '💧',
        dayPart: DayPart.morning,
        repeatRule: RepeatRule.daily,
        customWeekdays: const {},
        createdAt: addDays(today, -40),
      ),
      Habit(
        id: 'habit-stretch',
        name: 'Stretch for 10 minutes',
        emoji: '🧘',
        dayPart: DayPart.morning,
        repeatRule: RepeatRule.daily,
        customWeekdays: const {},
        createdAt: addDays(today, -40),
      ),
      Habit(
        id: 'habit-walk',
        name: 'Walk outside',
        emoji: '🏃',
        dayPart: DayPart.afternoon,
        repeatRule: RepeatRule.daily,
        customWeekdays: const {},
        createdAt: addDays(today, -40),
      ),
      Habit(
        id: 'habit-read',
        name: 'Read 10 pages',
        emoji: '📖',
        dayPart: DayPart.evening,
        repeatRule: RepeatRule.daily,
        customWeekdays: const {},
        createdAt: addDays(today, -40),
      ),
      Habit(
        id: 'habit-plan',
        name: 'Plan tomorrow',
        emoji: '✍️',
        dayPart: DayPart.evening,
        repeatRule: RepeatRule.weekdays,
        customWeekdays: const {},
        createdAt: addDays(today, -40),
      ),
    ];

    Set<int> daySet(int max, {Set<int> skip = const {}}) => {
          for (var day = 0; day <= max; day++)
            if (!skip.contains(day)) day,
        };

    final doneDays = <String, Set<int>>{
      'habit-water': {
        ...daySet(13),
        15,
        16,
        17,
        19,
        20,
        21,
        23,
        24,
        25,
        27,
        28,
        29,
        31,
      },
      'habit-stretch': {
        ...daySet(4),
        6,
        7,
        8,
        11,
        12,
        13,
        15,
        16,
        17,
        18,
        20,
        21,
        23,
        24,
        25,
        27,
        28,
        29,
      },
      'habit-walk': {
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        9,
        10,
        11,
        12,
        14,
        15,
        16,
        18,
        19,
        20,
        22,
        23,
        25,
        26,
        27,
      },
      'habit-read': {
        1,
        2,
        3,
        5,
        6,
        7,
        9,
        10,
        11,
        13,
        14,
        15,
        17,
        18,
        19,
        21,
        22,
        23,
        25,
        26,
        27,
      },
      'habit-plan': daySet(27, skip: const {4, 11, 18, 25}),
    };

    final completions = <String, Set<String>>{};
    for (final habit in habits) {
      final dates = <String>{};
      for (final daysAgo in doneDays[habit.id] ?? const <int>{}) {
        final date = addDays(today, -daysAgo);
        final scheduled = switch (habit.repeatRule) {
          RepeatRule.daily => true,
          RepeatRule.weekdays =>
            date.weekday >= DateTime.monday && date.weekday <= DateTime.friday,
          RepeatRule.custom => habit.customWeekdays.contains(date.weekday),
        };
        if (scheduled) dates.add(dateKey(date));
      }
      completions[habit.id] = dates;
    }

    return HabitStore(habits: habits, completions: completions, clock: clock);
  }

  final DateTime Function() _clock;
  final List<Habit> _habits;
  final Map<String, Set<String>> _completions;
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<Habit> get allHabits => List<Habit>.unmodifiable(_habits);

  List<Habit> get activeHabits =>
      _sorted(_habits.where((habit) => !habit.archived));

  List<Habit> get pausedHabits =>
      _sorted(_habits.where((habit) => habit.archived));

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  List<Habit> _sorted(Iterable<Habit> source) {
    final list = source.toList();
    list.sort((a, b) {
      final byPart = a.dayPart.index.compareTo(b.dayPart.index);
      if (byPart != 0) return byPart;
      final byCreated = a.createdAt.compareTo(b.createdAt);
      if (byCreated != 0) return byCreated;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return List<Habit>.unmodifiable(list);
  }

  bool isHabitScheduledOn(Habit habit, DateTime date) {
    final day = dateOnly(date);
    if (day.isBefore(dateOnly(habit.createdAt))) return false;
    return habit.isScheduledOn(day);
  }

  List<Habit> habitsForDay(DateTime date) =>
      _sorted(_habits.where((habit) => isHabitScheduledOn(habit, date)));

  bool isCompleted(String habitId, DateTime date) =>
      _completions[habitId]?.contains(dateKey(date)) ?? false;

  int completedCount(DateTime date) {
    var count = 0;
    for (final habit in habitsForDay(date)) {
      if (isCompleted(habit.id, date)) count++;
    }
    return count;
  }

  void setCompleted(String habitId, DateTime date, bool completed) {
    final habit = habitById(habitId);
    if (habit == null || !isHabitScheduledOn(habit, date)) return;
    final key = dateKey(date);
    final dates = _completions.putIfAbsent(habitId, () => <String>{});
    final changed = completed ? dates.add(key) : dates.remove(key);
    if (changed) notifyListeners();
  }

  bool toggleCompleted(String habitId, DateTime date) {
    final next = !isCompleted(habitId, date);
    setCompleted(habitId, date, next);
    return next;
  }

  Habit addHabit(HabitDraft draft) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: draft.name,
      emoji: draft.emoji,
      dayPart: draft.dayPart,
      repeatRule: draft.repeatRule,
      customWeekdays: Set<int>.unmodifiable(draft.customWeekdays),
      createdAt: _clock(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    notifyListeners();
  }

  void setArchived(String habitId, bool archived) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(archived: archived);
    notifyListeners();
  }

  DeletedHabit? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return null;
    final habit = _habits.removeAt(index);
    final dates = _completions.remove(habitId) ?? <String>{};
    notifyListeners();
    return DeletedHabit(
      habit: habit,
      completedDates: Set<String>.from(dates),
      index: index,
    );
  }

  void restoreHabit(DeletedHabit deleted) {
    if (habitById(deleted.habit.id) != null) return;
    final index = deleted.index < 0
        ? 0
        : (deleted.index > _habits.length ? _habits.length : deleted.index);
    _habits.insert(index, deleted.habit);
    _completions[deleted.habit.id] = Set<String>.from(deleted.completedDates);
    notifyListeners();
  }

  int currentStreak(String habitId, {DateTime? through}) {
    final habit = habitById(habitId);
    if (habit == null || habit.archived) return 0;
    final end = dateOnly(through ?? _clock());
    var cursor = end;
    if (isHabitScheduledOn(habit, cursor) && !isCompleted(habitId, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    for (var i = 0; i < 370; i++) {
      if (isHabitScheduledOn(habit, cursor)) {
        if (isCompleted(habitId, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in activeHabits) {
      final streak = currentStreak(habit.id);
      if (streak > best) best = streak;
    }
    return best;
  }

  WeekSummary weekSummary(DateTime weekStart) {
    final start = startOfWeek(weekStart);
    final currentDay = today;
    final days = <DayProgress>[];
    var completed = 0;
    var scheduled = 0;
    var perfectDays = 0;

    for (var index = 0; index < 7; index++) {
      final date = addDays(start, index);
      final future = date.isAfter(currentDay);
      final habits = habitsForDay(date);
      final done = habits.where((habit) => isCompleted(habit.id, date)).length;
      final day = DayProgress(
        date: date,
        completed: done,
        scheduled: habits.length,
        isFuture: future,
      );
      days.add(day);
      if (!future) {
        completed += done;
        scheduled += habits.length;
        if (day.isPerfect) perfectDays++;
      }
    }

    return WeekSummary(
      start: start,
      days: days,
      completed: completed,
      scheduled: scheduled,
      perfectDays: perfectDays,
    );
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing from the widget tree.');
    return scope!.notifier!;
  }

  static HabitStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing from the widget tree.');
    return scope!.notifier!;
  }
}
