import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) {
    return showHabitEditor(context, store);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final hasHabits = habits.isNotEmpty;

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: [
            SliverAppBar.large(
              title: const Text('Today'),
              actions: hasHabits
                  ? [
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: FilledButton.icon(
                          onPressed: () => _addHabit(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add habit'),
                        ),
                      ),
                    ]
                  : null,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'LOAD 20-0',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      fullDateLabel(store.today),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Small wins, stacked daily.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _DailyProgressCard(store: store),
                    const SizedBox(height: 24),
                    if (hasHabits) ...[
                      Semantics(
                        header: true,
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        store.allDoneToday
                            ? 'Everything is checked off.'
                            : 'Tap a habit to check it off.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      for (final habit in habits) ...[
                        _HabitChecklistTile(habit: habit, store: store),
                        const SizedBox(height: 10),
                      ],
                      if (store.allDoneToday) ...[
                        const SizedBox(height: 6),
                        const _DayCompleteBanner(),
                      ],
                    ] else
                      EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'A fresh page',
                        message:
                            'Add one small habit and your daily checklist will show up right here.',
                        action: FilledButton.icon(
                          onPressed: () => _addHabit(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add your first habit'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.habits.length;
    final done = store.doneTodayCount;
    final allDone = store.allDoneToday;
    final rate = store.todayRate;
    final streak = store.currentStreak;
    final percent = (rate * 100).round();

    final String headline;
    final String supporting;
    if (total == 0) {
      headline = 'Start with one habit';
      supporting = 'Add a habit and your progress will grow here.';
    } else if (allDone) {
      headline = 'All done today';
      supporting = 'A clean sweep. Let the streak build.';
    } else {
      headline = '$done of $total complete';
      supporting = '${total - done} to go. One check at a time.';
    }

    final ring = ProgressRing(
      progress: rate,
      centerLabel: '$percent%',
      caption: 'done',
      semanticsLabel: total == 0
          ? 'Daily progress'
          : 'Daily progress, $done of $total habits complete',
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daily progress',
          style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: 6),
        Text(
          headline,
          style: theme.textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          supporting,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        _StreakPill(streak: streak),
      ],
    );

    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 260) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: ring),
                const SizedBox(height: 18),
                details,
              ],
            );
          }

          return Row(
            children: [
              ring,
              const SizedBox(width: 18),
              Expanded(child: details),
            ],
          );
        },
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = streak == 0 ? 'Start a streak today' : '$streak-day streak';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 18,
            color: scheme.onTertiaryContainer,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onTertiaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitChecklistTile extends StatelessWidget {
  const _HabitChecklistTile({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  void _toggle() {
    final wasDone = store.isDoneToday(habit.id);
    if (wasDone) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.lightImpact();
    }
    store.toggleHabit(habit.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = store.isDoneToday(habit.id);
    final accent = habitAccentFor(habit.color, theme.brightness);
    final background = done
        ? Color.alphaBlend(
            accent.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.17 : 0.09,
            ),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final borderColor = done
        ? accent.withValues(alpha: 0.5)
        : scheme.outlineVariant.withValues(alpha: 0.55);
    final statusLabel = done ? 'done' : 'not done';

    return Semantics(
      label: '${habit.name}, ${habit.period.label}, $statusLabel',
      hint: done ? 'Double tap to uncheck' : 'Double tap to check off',
      button: true,
      checked: done,
      onTap: _toggle,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  HabitGlyph(icon: habit.icon, accent: habit.color, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style:
                              theme.textTheme.titleMedium?.copyWith(
                                color: done
                                    ? scheme.onSurfaceVariant
                                    : scheme.onSurface,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: scheme.onSurfaceVariant,
                                height: 1.25,
                              ) ??
                              const TextStyle(),
                          child: Text(habit.name),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          done
                              ? '${habit.period.label} · Done'
                              : habit.period.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: done ? accent : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done ? accent : scheme.outline,
                        width: 2.2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<bool>(true),
                              size: 21,
                              color: onHabitAccent(accent),
                            )
                          : const SizedBox.shrink(key: ValueKey<bool>(false)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCompleteBanner extends StatelessWidget {
  const _DayCompleteBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SurfaceCard(
      color: scheme.primaryContainer,
      borderColor: Colors.transparent,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.celebration_rounded,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day closed out',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Every habit is checked. Let it rest.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    height: 1.35,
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
