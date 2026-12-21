import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../date_labels.dart';
import '../habit_store.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final today = HabitStore.dateOnly(DateTime.now());
    final habits = store.habits;
    final completed = store.completedCountForDay(today);
    final progress = store.progressForDay(today);
    final allDone = habits.isNotEmpty && completed == habits.length;

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  longDate(today),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _DailyProgressCard(
            completed: completed,
            total: habits.length,
            progress: progress,
            allDone: allDone,
          ),
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  "Today's checklist",
                  style: theme.textTheme.titleLarge,
                ),
              ),
              if (habits.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$completed of ${habits.length}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (habits.isEmpty)
            _EmptyTodayCard(
              onAdd: () => showAddHabitSheet(context, store),
            )
          else ...<Widget>[
            for (final habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HabitChecklistTile(
                  habit: habit,
                  completed: store.isCompleted(today, habit.id),
                  streak: store.streakFor(habit.id, today: today),
                  onTap: () {
                    if (store.isCompleted(today, habit.id)) {
                      HapticFeedback.selectionClick();
                    } else {
                      HapticFeedback.mediumImpact();
                    }
                    store.toggleHabit(today, habit.id);
                  },
                ),
              ),
            if (allDone) ...<Widget>[
              const SizedBox(height: 4),
              const _AllDoneCard(),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => showAddHabitSheet(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a habit'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.completed,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final int completed;
  final int total;
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final onContainer = colorScheme.onPrimaryContainer;
    final title = total == 0
        ? 'A fresh start'
        : allDone
            ? 'All done for today'
            : 'Keep it light';
    final message = total == 0
        ? 'Add one small habit and begin today.'
        : allDone
            ? 'Every habit is checked off. Enjoy the calm.'
            : '${total - completed} ${total - completed == 1 ? 'habit' : 'habits'} left. One small step at a time.';

    final semanticsLabel = total == 0
        ? 'No habits yet. Add one to begin.'
        : "Today's progress: $completed of $total habits complete, ${(progress * 100).round()} percent.";

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 92,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: onContainer.withValues(alpha: 0.14),
                        color: onContainer,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '${(progress * 100).round()}%',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: onContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'done',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: onContainer.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: onContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: onContainer.withValues(alpha: 0.82),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitChecklistTile extends StatelessWidget {
  const _HabitChecklistTile({
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onTap,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final streakLabel = streak == 1 ? '1 day streak' : '$streak day streak';

    return Semantics(
      button: true,
      checked: completed,
      label:
          '${habit.name}. ${completed ? 'Done today' : 'Not done today'}. ${streak > 0 ? streakLabel : 'No streak yet'}.',
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: completed
                ? semantic.successContainer
                : colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: completed
                  ? semantic.success.withValues(alpha: 0.35)
                  : colorScheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: habitTint(colorScheme, habit.tint),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            habit.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              height: 1.25,
                              decoration:
                                  completed ? TextDecoration.lineThrough : null,
                              decorationColor: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 10,
                            runSpacing: 3,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              _MetaLabel(
                                icon: completed
                                    ? Icons.check_circle_rounded
                                    : Icons.touch_app_rounded,
                                text: completed
                                    ? 'Done today'
                                    : 'Tap to check off',
                                color: completed
                                    ? semantic.success
                                    : colorScheme.onSurfaceVariant,
                              ),
                              if (streak > 0)
                                _MetaLabel(
                                  icon: Icons.local_fire_department_rounded,
                                  text: streakLabel,
                                  color: semantic.warning,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color:
                            completed ? semantic.success : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: completed
                              ? semantic.success
                              : colorScheme.outline,
                          width: 2,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: completed
                            ? Icon(
                                Icons.check_rounded,
                                key: const ValueKey<String>('checked'),
                                size: 22,
                                color: colorScheme.onPrimary,
                              )
                            : const SizedBox.shrink(
                                key: ValueKey<String>('unchecked'),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: semantic.successContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.self_improvement_rounded,
            color: semantic.success,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'All done for today',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: semantic.onSuccessContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Take a moment to enjoy the calm.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.onSuccessContainer.withValues(alpha: 0.8),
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

class _EmptyTodayCard extends StatelessWidget {
  const _EmptyTodayCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.eco_rounded,
              size: 32,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your checklist is clear',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Add one small habit to begin. You can always add more later.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first habit'),
            ),
          ),
        ],
      ),
    );
  }
}
