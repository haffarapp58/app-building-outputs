import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';

const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = [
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateUtils.dateOnly(DateTime.now());
  }

  bool get _isToday => DateUtils.isSameDay(_selectedDay, DateTime.now());

  void _shiftDay(int delta) {
    setState(() {
      _selectedDay = _selectedDay.add(Duration(days: delta));
    });
  }

  void _goToToday() {
    setState(() {
      _selectedDay = DateUtils.dateOnly(DateTime.now());
    });
  }

  Future<void> _openAddSheet() async {
    final draft = await showModalBottomSheet<HabitDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddHabitSheet(),
    );
    if (draft != null) {
      widget.store.addHabit(draft.name, draft.icon, draft.color);
    }
  }

  String _dayLabel(DateTime day) {
    final today = DateUtils.dateOnly(DateTime.now());
    final diff = DateUtils.dateOnly(day).difference(today).inDays;
    if (diff == 0) {
      return 'Today';
    }
    if (diff == -1) {
      return 'Yesterday';
    }
    return '${_weekdays[day.weekday - 1]}, ${_months[day.month - 1]} ${day.day}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        actions: [
          if (!_isToday)
            TextButton.icon(
              onPressed: _goToToday,
              icon: const Icon(Icons.today),
              label: const Text('Today'),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final habits = widget.store.habits;
          final completed = widget.store.completedCount(_selectedDay);
          final total = habits.length;
          final progress = total == 0 ? 0.0 : completed / total;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => _shiftDay(-1),
                              icon: const Icon(Icons.chevron_left),
                              tooltip: 'Previous day',
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    _dayLabel(_selectedDay),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_weekdays[_selectedDay.weekday - 1]}, '
                                    '${_months[_selectedDay.month - 1]} '
                                    '${_selectedDay.day}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: _isToday ? null : () => _shiftDay(1),
                              icon: const Icon(Icons.chevron_right),
                              tooltip: 'Next day',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$completed of $total completed',
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              '${(progress * 100).round()}%',
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: habits.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          final done = habit.isCompletedOn(_selectedDay);
                          final streak = habit.currentStreak(_selectedDay);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Dismissible(
                              key: ValueKey(habit.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.delete_outline,
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                              onDismissed: (_) =>
                                  widget.store.removeHabit(habit.id),
                              child: Card(
                                margin: EdgeInsets.zero,
                                child: ListTile(
                                  onTap: () =>
                                      widget.store.toggle(habit.id, _selectedDay),
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        habit.color.withValues(alpha: 0.18),
                                    child: Text(
                                      habit.icon,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                  title: Text(
                                    habit.name,
                                    style: TextStyle(
                                      decoration: done
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  subtitle: Text(
                                    streak > 0
                                        ? '🔥 $streak day streak'
                                        : 'Not started',
                                  ),
                                  trailing: Checkbox(
                                    value: done,
                                    onChanged: (_) => widget.store
                                        .toggle(habit.id, _selectedDay),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add),
        label: const Text('Habit'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌱', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              'No habits yet',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to add your first daily habit.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
