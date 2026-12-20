import 'package:flutter/material.dart';

import '../models.dart';

class TeamBadge extends StatelessWidget {
  const TeamBadge({
    super.key,
    required this.team,
    this.size = 48,
  });

  final Team team;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: team.color,
        shape: BoxShape.circle,
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            team.shortName,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.29,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class LeagueMark extends StatelessWidget {
  const LeagueMark({
    super.key,
    required this.league,
    this.size = 32,
  });

  final League league;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Text(
        league.emoji,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: size * 0.5, height: 1.0),
      ),
    );
  }
}

class MatchStatusPill extends StatelessWidget {
  const MatchStatusPill({
    super.key,
    required this.match,
    this.prominentLive = false,
  });

  final Match match;
  final bool prominentLive;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color background;
    final Color foreground;
    final Widget leading;
    final String label;

    switch (match.status) {
      case MatchStatus.live:
        background = scheme.errorContainer;
        foreground = scheme.onErrorContainer;
        leading = Container(
          width: 8,
          height: 8,
          decoration:
              BoxDecoration(color: scheme.error, shape: BoxShape.circle),
        );
        label = prominentLive ? 'مباشر الآن' : 'مباشر';
      case MatchStatus.upcoming:
        background = scheme.surfaceContainerHighest;
        foreground = scheme.onSurfaceVariant;
        leading = Icon(Icons.schedule_rounded, size: 14, color: foreground);
        label = 'قادمة';
      case MatchStatus.finished:
        background = scheme.surfaceContainerHighest;
        foreground = scheme.onSurfaceVariant;
        leading = Icon(Icons.check_circle_outline_rounded,
            size: 14, color: foreground);
        label = 'انتهت';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          leading,
          const SizedBox(width: 6),
          Text(
            label,
            maxLines: 1,
            style: textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryPill extends StatelessWidget {
  const CategoryPill({
    super.key,
    required this.label,
    this.background,
    this.foreground,
  });

  final String label;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color pillBackground = background ?? scheme.secondaryContainer;
    final Color pillForeground = foreground ?? scheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: pillBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: pillForeground,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
      ),
    );
  }
}

class AppFilterItem {
  const AppFilterItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
}

class AppFilterBar extends StatelessWidget {
  const AppFilterBar({
    super.key,
    required this.items,
  });

  final List<AppFilterItem> items;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: <Widget>[
          for (final AppFilterItem item in items)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(item.label),
                selected: item.selected,
                onSelected: (_) => item.onSelected(),
                showCheckmark: true,
                checkmarkColor: scheme.onSecondaryContainer,
                selectedColor: scheme.secondaryContainer,
                backgroundColor: scheme.surfaceContainerHigh,
                labelStyle: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: item.selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                side: BorderSide(
                  color: item.selected
                      ? Colors.transparent
                      : scheme.outlineVariant.withValues(alpha: 0.6),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.actionIcon = Icons.explore_rounded,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 104,
            height: 104,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 46, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
