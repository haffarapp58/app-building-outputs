import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onOpenHabits,
  });

  final HabitStore store;
  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final DateTime day = store.selectedDay;
          final bool hasHabits = store.hasHabits;

          return CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('Today'),
                actions: <Widget>[
                  if (!store.isViewingToday)
                    IconButton(
                      tooltip: 'Back to today',
                      onPressed: store.goToToday,
                      icon: const Icon(Icons.today_outlined),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    _DaySwitcher(store: store),
                    const SizedBox(height: 16),
                    if (!hasHabits) ...<Widget>[
                      EmptyState(
                        icon: Icons.playlist_add_check_circle_outlined,
                        title: 'Start with one small habit',
                        message:
                            'Add a habit you can finish in a couple of minutes. '
                            'A short checklist is easier to keep.',
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: onOpenHabits,
                        icon: const Icon(Icons.add),
                        label: const Text('Add your first habit'),
                      ),
                    ] else ...<Widget>[
                      _ProgressCard(store: store),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: store.allDoneForSelectedDay
                            ? null
                            : () {
                                HapticFeedback.mediumImpact();
                                store.markAllDone();
                              },
                        icon: Icon(
                          store.allDoneForSelectedDay
                              ? Icons.task_alt
                              : Icons.done_all,
                        ),
                        label: Text(
                          store.allDoneForSelectedDay
                              ? 'All done'
                              : 'Mark all done',
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Daily checklist',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            '${store.completedCount} of ${store.habitCount}',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final habit in store.habits) ...<Widget>[
                        HabitCheckTile(
                          habit: habit,
                          day: day,
                          onToggle: () => store.toggleHabit(habit),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DaySwitcher extends StatelessWidget {
  const _DaySwitcher({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateTime day = store.selectedDay;
    final String label = store.isViewingToday
        ? 'Today, ${shortDate(day)}'
        : longDate(day);

    return Row(
      children: <Widget>[
        IconButton.outlined(
          tooltip: 'Previous day',
          onPressed: store.previousDay,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton.outlined(
          tooltip: 'Next day',
          onPressed: store.canGoForward ? store.nextDay : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double progress = store.progress;
    final String message;

    if (progress == 0) {
      message = 'A fresh start. Pick one habit and begin.';
    } else if (progress >= 1) {
      message = 'Every habit is checked off. Enjoy the win.';
    } else {
      message = 'Keep the rhythm going, one check at a time.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  store.isViewingToday
                      ? 'Today'
                      : relativeDate(store.selectedDay),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${store.completedCount} of ${store.habitCount} habits',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder:
                        (BuildContext context, double value, Widget? child) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            backgroundColor: scheme.surfaceContainerHighest,
                            color: scheme.primary,
                            semanticsLabel: 'Daily progress',
                            semanticsValue: '${(value * 100).round()}',
                          );
                        },
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
