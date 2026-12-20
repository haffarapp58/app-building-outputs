import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/week_strip.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime _selected = HabitStore.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final DateTime today = HabitStore.dateOnly(DateTime.now());
    final bool isToday =
        HabitStore.keyFor(_selected) == HabitStore.keyFor(today);
    final bool isPerfect = store.isPerfect(_selected);
    final int done = store.doneCount(_selected);
    final int total = store.habitCount;
    final double progress = store.dayProgress(_selected);

    return SafeArea(
      top: false,
      child: Column(
        children: <Widget>[
          WeekStrip(
            selected: _selected,
            today: today,
            onSelected: (DateTime day) {
              setState(() => _selected = day);
            },
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                _ProgressCard(
                  done: done,
                  total: total,
                  progress: progress,
                  isPerfect: isPerfect,
                  isToday: isToday,
                  dateLabel: relativeDate(_selected, today),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        isToday ? 'Daily checklist' : 'Checklist',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '$done of $total',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (store.isEmpty)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'No habits yet',
                    message:
                        'Add your first habit to start a calm daily checklist.',
                    actionLabel: 'Add habit',
                    onAction: () => showHabitSheet(context),
                  )
                else
                  ...store.habits.map((Habit habit) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitTile(
                        habit: habit,
                        date: _selected,
                        onTap: () {
                          final bool wasPerfect = store.isPerfect(_selected);
                          HapticFeedback.selectionClick();
                          store.toggle(habit, _selected);
                          if (!wasPerfect && store.isPerfect(_selected)) {
                            HapticFeedback.mediumImpact();
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isToday
                                        ? 'All done for today. Nice work.'
                                        : 'All done for ${relativeDate(_selected, today)}.',
                                  ),
                                ),
                              );
                          }
                        },
                        onLongPress: () =>
                            showHabitSheet(context, habit: habit),
                      ),
                    );
                  }),
              ],
            ),
          ),
          if (!store.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => showHabitSheet(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.isPerfect,
    required this.isToday,
    required this.dateLabel,
  });

  final int done;
  final int total;
  final double progress;
  final bool isPerfect;
  final bool isToday;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = successColor(theme.brightness);
    final int percent = (progress * 100).round();

    String message;
    if (total == 0) {
      message = 'Add a habit to begin your daily rhythm.';
    } else if (isPerfect) {
      message = isToday
          ? 'Every habit is checked off. Enjoy the win.'
          : 'Every habit was checked off on this day.';
    } else if (done == 0) {
      message = 'Tap a habit to check it off and start your streak.';
    } else {
      final int left = total - done;
      message = left == 1
          ? 'One habit left. You are almost there.'
          : '$left habits left. Keep the momentum going.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        isToday ? 'Today\'s progress' : 'Progress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        total == 0
                            ? dateLabel
                            : '$done of $total habits complete',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (isPerfect)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 40,
                    color: success,
                  )
                else
                  Text(
                    '$percent%',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: isPerfect ? success : scheme.primary,
                );
              },
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  isPerfect
                      ? Icons.celebration_rounded
                      : Icons.auto_awesome_rounded,
                  size: 18,
                  color: isPerfect ? success : scheme.tertiary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
