import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final habits = store.habits;
    final total = habits.length;
    final done = store.todayCompleted;
    final progress = store.todayProgress;
    final today = store.today;

    final visibleHabits = store.keepCompletedVisible
        ? habits
        : habits.where((habit) => !store.isDone(habit.id)).toList();
    final hiddenCount = total - visibleHabits.length;

    final grouped = <DayPart, List<Habit>>{};
    for (final part in DayPart.values) {
      final items = visibleHabits
          .where((habit) => habit.dayPart == part)
          .toList();
      if (items.isNotEmpty) grouped[part] = items;
    }

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: [
        SliverAppBar.large(
          pinned: true,
          title: const Text('Load 33-0'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                tooltip: 'New habit',
                onPressed: () => showHabitEditorFlow(context),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList.list(
            children: [
              _TodayHero(
                date: today,
                done: done,
                total: total,
                progress: progress,
              ),
              const SizedBox(height: 24),
              if (total == 0)
                _EmptyToday(onCreate: () => showHabitEditorFlow(context))
              else ...[
                _ChecklistHeader(done: done, total: total),
                const SizedBox(height: 16),
                if (visibleHabits.isEmpty)
                  _AllHiddenCard(
                    total: total,
                    onShow: () {
                      if (store.hapticsEnabled) {
                        HapticFeedback.selectionClick();
                      }
                      store.setKeepCompletedVisible(true);
                    },
                  )
                else ...[
                  for (final entry in grouped.entries) ...[
                    _GroupHeader(
                      part: entry.key,
                      done: entry.value
                          .where((habit) => store.isDone(habit.id))
                          .length,
                      total: entry.value.length,
                    ),
                    const SizedBox(height: 8),
                    for (final habit in entry.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitCheckTile(
                          habit: habit,
                          done: store.isDone(habit.id),
                          onToggle: () => _toggle(context, store, habit),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                  if (hiddenCount > 0)
                    _HiddenNote(
                      count: hiddenCount,
                      onShow: () {
                        if (store.hapticsEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        store.setKeepCompletedVisible(true);
                      },
                    ),
                  if (done == total) ...[
                    const SizedBox(height: 4),
                    const _AllDoneNote(),
                  ],
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitEditorFlow(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'One check at a time.',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _toggle(BuildContext context, HabitStore store, Habit habit) {
    final wasDone = store.isDone(habit.id);
    if (store.hapticsEnabled) {
      if (wasDone) {
        HapticFeedback.selectionClick();
      } else {
        HapticFeedback.mediumImpact();
      }
    }
    store.toggle(habit.id);
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.date,
    required this.done,
    required this.total,
    required this.progress,
  });

  final DateTime date;
  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final onHero = scheme.onPrimary;
    final base = scheme.primary;
    final end = Color.lerp(base, onHero, 0.16)!;

    final String title;
    final String subtitle;
    if (total == 0) {
      title = 'Build your daily rhythm.';
      subtitle = 'Add a habit and start with one small check.';
    } else if (done == total) {
      title = 'All done. Lovely work.';
      subtitle = 'Every habit is checked off for today.';
    } else if (done == 0) {
      title = 'Ready when you are.';
      subtitle = '0 of $total habits checked';
    } else {
      title = '${total - done} to go. Keep going.';
      subtitle = '$done of $total habits checked';
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [base, end],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned(
            right: -48,
            top: -60,
            child: _HeroBlob(
              size: 190,
              color: onHero.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -70,
            child: _HeroBlob(
              size: 170,
              color: onHero.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: onHero.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        formatFullDate(date),
                        style: text.labelLarge?.copyWith(
                          color: onHero.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TODAY'S LOAD",
                            style: text.labelSmall?.copyWith(
                              color: onHero.withValues(alpha: 0.8),
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            style: text.headlineSmall?.copyWith(
                              color: onHero,
                              fontWeight: FontWeight.w800,
                              height: 1.12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subtitle,
                            style: text.bodyMedium?.copyWith(
                              color: onHero.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ProgressRing(
                      progress: progress,
                      done: done,
                      total: total,
                      color: onHero,
                      trackColor: onHero.withValues(alpha: 0.22),
                      labelColor: onHero,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBlob extends StatelessWidget {
  const _HeroBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            "Today's checklist",
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$done of $total',
            style: text.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.part,
    required this.done,
    required this.total,
  });

  final DayPart part;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(part.icon, size: 18, color: scheme.primary),
        const SizedBox(width: 8),
        Text(
          part.label,
          style: text.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Divider(
            color: scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$done/$total',
          style: text.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.checklist_rounded,
              size: 42,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'A fresh page for today',
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick one small habit to begin. You can add more whenever you are ready.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create your first habit'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllHiddenCard extends StatelessWidget {
  const _AllHiddenCard({required this.total, required this.onShow});

  final int total;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          scheme.primary.withValues(alpha: 0.08),
          scheme.surfaceContainerLow,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.celebration_rounded,
              size: 34,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Today's list is clear",
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'You have checked off all $total habits. They are tucked away for now.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onShow,
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('Show completed habits'),
          ),
        ],
      ),
    );
  }
}

class _HiddenNote extends StatelessWidget {
  const _HiddenNote({required this.count, required this.onShow});

  final int count;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(
            count == 1
                ? '1 completed habit is hidden.'
                : '$count completed habits are hidden.',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          TextButton(
            onPressed: onShow,
            child: const Text('Show'),
          ),
        ],
      ),
    );
  }
}

class _AllDoneNote extends StatelessWidget {
  const _AllDoneNote();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            Icons.celebration_rounded,
            color: scheme.onPrimaryContainer,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'All done for today. Enjoy the rest of your day.',
              style: text.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
