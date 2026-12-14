import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_dialog.dart';
import '../widgets/habit_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitStore _store = HabitStore();

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  String _todayLabel(DateTime now) =>
      '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}';

  Future<void> _openAddHabit() async {
    final draft = await showDialog<NewHabitDraft>(
      context: context,
      builder: (context) => const AddHabitDialog(),
    );
    if (!mounted || draft == null) {
      return;
    }
    _store.addHabit(name: draft.name, emoji: draft.emoji);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('"${draft.name}" added to today')));
  }

  void _deleteHabit(Habit habit) {
    final index = _store.habits.indexWhere((item) => item.id == habit.id);
    final removed = _store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${removed.name}" deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.restoreHabit(removed, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Daily Checklist'),
            const SizedBox(height: 2),
            Text(
              _todayLabel(now),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabit,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, child) {
            final habits = _store.habits;
            return Column(
              children: [
                if (habits.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: _ProgressCard(
                      completed: _store.completedToday,
                      total: _store.totalToday,
                      allDone: _store.allDone,
                      progress: _store.todayProgress,
                    ),
                  ),
                Expanded(
                  child: habits.isEmpty
                      ? _EmptyHabits(onAdd: _openAddHabit)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                          itemCount: habits.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final habit = habits[index];
                            return HabitTile(
                              habit: habit,
                              now: now,
                              onToggle: () => _store.toggleHabit(habit.id),
                              onDelete: () => _deleteHabit(habit),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completed,
    required this.total,
    required this.allDone,
    required this.progress,
  });

  final int completed;
  final int total;
  final bool allDone;
  final double progress;

  String get _message {
    if (allDone) {
      return 'Perfect day. Keep the streak alive!';
    }
    if (completed == 0) {
      return 'A fresh start — check off one habit.';
    }
    final remaining = total - completed;
    return remaining == 1
        ? 'One habit left to finish the day.'
        : '$remaining habits left to finish the day.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onContainer = scheme.onPrimaryContainer;
    final habitLabel = total == 1 ? 'habit' : 'habits';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      allDone ? Icons.celebration_rounded : Icons.today_rounded,
                      size: 18,
                      color: onContainer.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      allDone ? 'ALL DONE' : 'TODAY',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: onContainer.withValues(alpha: 0.8),
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '$completed of $total $habitLabel',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: onContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onContainer.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: onContainer.withValues(alpha: 0.12),
                    color: onContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 68,
            height: 68,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  backgroundColor: onContainer.withValues(alpha: 0.12),
                  color: onContainer,
                ),
                Center(
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: onContainer,
                      fontWeight: FontWeight.w700,
                    ),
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

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Text('🌱', style: TextStyle(fontSize: 42)),
            ),
            const SizedBox(height: 20),
            Text(
              'No habits yet',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                'Add your first habit and build a small daily routine.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first habit'),
            ),
          ],
        ),
      ),
    );
  }
}
