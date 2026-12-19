import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final total = store.habits.length;
    final done = store.doneToday;
    final remaining = total - done;

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Today'),
          actions: [
            IconButton(
              tooltip: 'New habit',
              onPressed: () => showHabitSheet(context),
              icon: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  formatLongDate(today),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (total == 0)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'Start your first habit',
                    message:
                        'Pick one small action you can repeat each day. '
                        'It will show up here as a simple checklist.',
                    actionLabel: 'Add your first habit',
                    onAction: () => showHabitSheet(context),
                  )
                else ...[
                  SectionCard(
                    child: Row(
                      children: [
                        ProgressRing(value: store.todayProgress),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$done of $total complete',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                remaining == 0
                                    ? 'Everything checked off. Enjoy the win.'
                                    : remaining == 1
                                        ? 'One habit left. Finish strong.'
                                        : '$remaining habits left today.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: store.todayProgress,
                                  minHeight: 8,
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                  color: store.todayProgress >= 1
                                      ? scheme.success
                                      : scheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge?.copyWith(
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
                  for (final habit in store.habits)
                    HabitCheckTile(
                      habit: habit,
                      today: today,
                      onToggle: () {
                        HapticFeedback.lightImpact();
                        store.toggleHabit(habit, today);
                      },
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => showHabitSheet(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
