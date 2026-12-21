import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/date_labels.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _addHabit(BuildContext context) async {
    final draft = await showHabitEditor(context);
    if (draft == null) return;

    store.addHabit(title: draft.title, icon: draft.icon);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${draft.title} added to your checklist')),
    );
  }

  void _toggleHabit(String habitId) {
    final wasComplete = store.isTodayComplete;
    HapticFeedback.selectionClick();
    store.toggle(habitId);
    if (!wasComplete && store.isTodayComplete) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final total = habits.length;
    final completed = store.completedToday;

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'STRESS 12',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _greeting(),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatFullDate(store.today),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.spa_rounded,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _DailyProgressCard(
                completed: completed,
                total: total,
                ratio: store.todayRatio,
              ),
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$completed of $total',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                const EmptyStateCard(
                  icon: Icons.playlist_add_check_circle_outlined,
                  title: 'Your checklist is open',
                  message: 'Add one small habit you can finish today. You can always add more later.',
                )
              else
                ...habits.map((habit) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitTile(
                      habit: habit,
                      completed: store.isCompleted(habit.id),
                      onToggle: () => _toggleHabit(habit.id),
                    ),
                  );
                }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _addHabit(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    total == 0 ? 'Create your first habit' : 'Add a habit',
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.completed,
    required this.total,
    required this.ratio,
  });

  final int completed;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.appColors;
    final isComplete = total > 0 && completed == total;
    final background = isComplete
        ? semantic.successContainer
        : scheme.primaryContainer;
    final foreground = isComplete
        ? semantic.onSuccessContainer
        : scheme.onPrimaryContainer;
    final percent = (ratio * 100).round();

    return Card(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    isComplete
                        ? Icons.celebration_rounded
                        : Icons.timelapse_rounded,
                    color: foreground,
                    size: 24,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isComplete
                        ? 'Today is complete'
                        : completed == 0
                        ? 'A gentle place to start'
                        : 'Keep the calm going',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    total == 0
                        ? 'Add a habit to begin your daily checklist.'
                        : isComplete
                        ? 'You made space for yourself today.'
                        : '$completed of $total habits checked off.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground.withValues(alpha: 0.82),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                      color: foreground,
                      backgroundColor: foreground.withValues(alpha: 0.16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    color: foreground,
                    backgroundColor: foreground.withValues(alpha: 0.16),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$percent%',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
