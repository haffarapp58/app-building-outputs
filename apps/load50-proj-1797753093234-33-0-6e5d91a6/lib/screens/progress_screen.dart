import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _range = 7;

  void _setRange(int value) {
    if (value == _range) return;
    final store = HabitScope.read(context);
    if (store.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    setState(() => _range = value);
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: [
        SliverAppBar.large(
          pinned: true,
          title: const Text('Progress'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList.list(
            children: [
              if (!store.hasHabits)
                _EmptyProgress(onCreate: () => showHabitEditorFlow(context))
              else ...[
                _RangeSelector(range: _range, onChanged: _setRange),
                const SizedBox(height: 16),
                _StatsGrid(store: store, days: _range),
                const SizedBox(height: 16),
                _ChartCard(store: store, days: _range),
                const SizedBox(height: 16),
                _ConsistencyCard(store: store, days: _range),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitEditorFlow(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.range, required this.onChanged});

  final int range;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<int>(
      segments: const <ButtonSegment<int>>[
        ButtonSegment<int>(value: 7, label: Text('7 days')),
        ButtonSegment<int>(value: 30, label: Text('30 days')),
      ],
      selected: <int>{range},
      onSelectionChanged: (selection) => onChanged(selection.first),
      expandedInsets: EdgeInsets.zero,
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.store, required this.days});

  final HabitStore store;
  final int days;

  @override
  Widget build(BuildContext context) {
    final average = (store.averageCompletion(days) * 100).round();
    final checkIns = store.completedInRange(days);
    final topStreak = store.topStreak;
    final perfect = store.perfectDays(days);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.donut_large_rounded,
                value: '$average%',
                label: 'Completion rate',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.task_alt_rounded,
                value: '$checkIns',
                label: 'Check-ins',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                value: '$topStreak ${topStreak == 1 ? 'day' : 'days'}',
                label: 'Top streak',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.auto_awesome_rounded,
                value: '$perfect',
                label: 'Perfect days',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: text.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.store, required this.days});

  final HabitStore store;
  final int days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final dayList = store.recentDays(days);
    final rates = dayList.map(store.dayCompletion).toList();
    final done = store.completedInRange(days);
    final possible = store.possibleInRange(days);
    final rangeLabel =
        '${formatShortDate(dayList.first)} to ${formatShortDate(dayList.last)}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily completion',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            rangeLabel,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          _BarChart(
            days: dayList,
            rates: rates,
            today: store.today,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.insights_rounded,
                size: 18,
                color: scheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$done of $possible check-ins completed in this stretch.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.days,
    required this.rates,
    required this.today,
  });

  final List<DateTime> days;
  final List<double> rates;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isWide = days.length <= 7;

    return Column(
      children: [
        SizedBox(
          height: 156,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < days.length; index++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 6 : 1.5,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final day = days[index];
                        final rate = rates[index].clamp(0.0, 1.0);
                        final barHeight = rate <= 0
                            ? 0.0
                            : (constraints.maxHeight * rate).clamp(
                                6.0,
                                constraints.maxHeight,
                              );
                        final isToday = isSameDay(day, today);
                        final radius = BorderRadius.circular(isWide ? 10 : 4);

                        return Semantics(
                          label:
                              '${weekdayName(day.weekday)}, '
                              '${(rate * 100).round()} percent',
                          excludeSemantics: true,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest
                                        .withValues(alpha: 0.8),
                                    borderRadius: radius,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 420),
                                  curve: Curves.easeOutCubic,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? scheme.primary
                                        : scheme.primary.withValues(alpha: 0.62),
                                    borderRadius: radius,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (isWide)
          Row(
            children: [
              for (var index = 0; index < days.length; index++)
                Expanded(
                  child: Center(
                    child: Text(
                      weekdayLetter(days[index].weekday),
                      style: text.labelMedium?.copyWith(
                        color: isSameDay(days[index], today)
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: isSameDay(days[index], today)
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: Text(
                  formatShortDate(days.first),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  formatShortDate(days[days.length ~/ 2]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  formatShortDate(days.last),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: text.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.store, required this.days});

  final HabitStore store;
  final int days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final habits = store.habitsByConsistency(days);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Habit consistency',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'How each habit is doing over the last $days days.',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < habits.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            _HabitConsistencyRow(
              habit: habits[index],
              rate: store.consistencyForHabit(habits[index], days),
              streak: store.streakFor(habits[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitConsistencyRow extends StatelessWidget {
  const _HabitConsistencyRow({
    required this.habit,
    required this.rate,
    required this.streak,
  });

  final Habit habit;
  final double rate;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = Color.alphaBlend(
      habit.color.withValues(alpha: isDark ? 0.34 : 0.18),
      scheme.surfaceContainerHighest,
    );
    final percent = (rate * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 18, height: 1.0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streak > 0 ? '$streak day streak' : 'No active streak',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label: '${habit.title} consistency',
            value: '$percent percent',
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: rate.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.8,
                    ),
                    color: scheme.primary,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.onCreate});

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
              Icons.insights_rounded,
              size: 42,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Nothing to chart yet',
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first habit and your progress will show up here.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a habit'),
            ),
          ),
        ],
      ),
    );
  }
}
