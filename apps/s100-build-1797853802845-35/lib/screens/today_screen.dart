import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../date_helpers.dart';
import '../habit_scope.dart';
import '../habit_store.dart';
import '../models.dart';
import '../widgets/common.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(
          pinned: true,
          title: Text('Stress 35'),
        ),
        if (habits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.checklist_rounded,
              title: 'A quieter routine starts here',
              message:
                  'Add one small habit you can check off each day. Keep it simple and kind to yourself.',
              actionLabel: 'Add your first habit',
              onAction: onAddHabit,
            ),
          )
        else ...<Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverList.list(
              children: <Widget>[
                Text(
                  formatFullDate(store.today).toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                _DailyProgressCard(store: store),
                const SizedBox(height: 24),
                SectionHeader(
                  title: "Today's checklist",
                  trailing: '${store.completedToday} of ${store.totalHabits} done',
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.builder(
              itemCount: habits.length,
              itemBuilder: (BuildContext context, int index) {
                final Habit habit = habits[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: index == habits.length - 1 ? 0 : 12),
                  child: HabitChecklistTile(
                    key: ValueKey<String>('habit-tile-${habit.id}'),
                    habit: habit,
                    done: store.isCompletedToday(habit),
                    onToggle: () {
                      final bool nowDone = store.toggleHabit(habit.id);
                      if (nowDone && store.completedToday == store.totalHabits) {
                        HapticFeedback.mediumImpact();
                      } else {
                        HapticFeedback.selectionClick();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic = AppSemanticColors.of(context);
    final int done = store.completedToday;
    final int total = store.totalHabits;
    final int remaining = store.remainingToday;
    final double ratio = store.todayProgress;
    final bool allDone = total > 0 && done == total;
    final bool halfway = done * 2 == total;
    final Color accent = allDone ? semantic.success : scheme.primary;
    final Color cardColor = allDone
        ? Color.alphaBlend(
            semantic.success.withValues(alpha: 0.14),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    final String headline;
    final String body;
    if (allDone) {
      headline = 'All done for today';
      body = 'Every habit checked. Enjoy the calm you made.';
    } else if (done == 0) {
      headline = 'A gentle start';
      body = 'Pick one small habit and check it off. That is enough to begin.';
    } else if (halfway) {
      headline = 'Halfway there';
      body = '${pluralize(remaining, 'habit')} to go. Keep the pace gentle.';
    } else if (ratio < 0.5) {
      headline = 'A calm start';
      body = '${pluralize(remaining, 'habit')} to go today. Small steps add up.';
    } else {
      headline = 'Almost there';
      body = 'Only ${pluralize(remaining, 'habit')} left on today\'s list.';
    }

    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      color: cardColor,
      borderColor: allDone ? semantic.success.withValues(alpha: 0.5) : null,
      child: Row(
        children: <Widget>[
          Semantics(
            label: 'Daily progress: $done of $total habits done',
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: ratio),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double value, Widget? child) {
                  return SizedBox(
                    width: 86,
                    height: 86,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: value.clamp(0.0, 1.0),
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            backgroundColor: allDone
                                ? semantic.success.withValues(alpha: 0.2)
                                : scheme.surfaceContainerHighest,
                            color: accent,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${(value * 100).round()}%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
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
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      allDone ? Icons.check_circle_rounded : Icons.wb_sunny_outlined,
                      size: 18,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        allDone ? 'ALL DONE' : 'TODAY',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  headline,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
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

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.done,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final Color accent = accentColor(habit.color, brightness);
    final Color onAccent = onAccentColor(brightness);
    final BorderRadius radius = BorderRadius.circular(20);
    final Color background = done
        ? Color.alphaBlend(
            accent.withValues(alpha: brightness == Brightness.dark ? 0.16 : 0.08),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final Color border = done
        ? accent.withValues(alpha: 0.48)
        : scheme.outlineVariant.withValues(alpha: 0.55);
    final String status = done ? 'Done today' : 'Tap to check off';

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. $status.',
      hint: done ? 'Double tap to mark as not done' : 'Double tap to mark as done',
      onTap: onToggle,
      child: ExcludeSemantics(
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              child: Row(
                children: <Widget>[
                  HabitGlyph(habit: habit, size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          status,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: done ? accent : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done ? accent : scheme.outline.withValues(alpha: 0.7),
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('checked'),
                              size: 20,
                              color: onAccent,
                            )
                          : const SizedBox(
                              key: ValueKey<String>('unchecked'),
                              width: 20,
                              height: 20,
                            ),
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
