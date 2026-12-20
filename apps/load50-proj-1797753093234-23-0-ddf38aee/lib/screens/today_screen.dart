import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime _day;

  @override
  void initState() {
    super.initState();
    _day = dateOnly(DateTime.now());
  }

  bool get _isToday => isSameDay(_day, DateTime.now());

  void _changeDay(int delta) {
    final today = dateOnly(DateTime.now());
    final candidate = addDays(_day, delta);
    if (candidate.isAfter(today)) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _day = candidate);
  }

  void _jumpToToday() {
    HapticFeedback.selectionClick();
    setState(() => _day = dateOnly(DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final store = widget.store;
    final habits = store.habits;
    final completed = store.completedOn(_day);
    final total = habits.length;
    final progress = store.progressOn(_day);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            title: Text(_isToday ? 'Today' : 'Checklist'),
            actions: <Widget>[
              if (!_isToday)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton(
                    onPressed: _jumpToToday,
                    child: const Text('Today'),
                  ),
                ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                _DateSwitcher(
                  day: _day,
                  isToday: _isToday,
                  onPrevious: () => _changeDay(-1),
                  onNext: () => _changeDay(1),
                ),
                const SizedBox(height: 16),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'A fresh start',
                    message:
                        'Add your first habit, then check it off each day.',
                    action: FilledButton.icon(
                      onPressed: widget.onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  )
                else ...<Widget>[
                  _ProgressCard(
                    completed: completed,
                    total: total,
                    progress: progress,
                    isToday: _isToday,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '$completed of $total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: HabitTile(
                        habit: habit,
                        done: store.isDone(habit.id, _day),
                        streak: store.currentStreak(habit),
                        onToggle: () => store.toggle(habit, _day),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: widget.onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateSwitcher extends StatelessWidget {
  const _DateSwitcher({
    required this.day,
    required this.isToday,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime day;
  final bool isToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Previous day',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  friendlyDate(day),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  longDate(day),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Next day',
            onPressed: isToday ? null : onNext,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completed,
    required this.total,
    required this.progress,
    required this.isToday,
  });

  final int completed;
  final int total;
  final double progress;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = total > 0 && completed == total;
    final noneDone = completed == 0;
    final dayLabel = isToday ? 'today' : 'that day';

    final String title;
    final String message;
    if (allDone) {
      title = isToday ? 'All done for today' : 'All done that day';
      message = 'Every habit is checked off. Enjoy the calm.';
    } else if (noneDone) {
      title = 'Ready when you are';
      message = 'Tap a habit to check it off. One is enough to start.';
    } else {
      title = 'Keep the momentum';
      final left = total - completed;
      message =
          '$left ${left == 1 ? 'habit' : 'habits'} left for $dayLabel.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          ProgressRing(
            value: progress,
            completed: completed,
            total: total,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  isToday ? "Today's progress" : 'Progress that day',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
