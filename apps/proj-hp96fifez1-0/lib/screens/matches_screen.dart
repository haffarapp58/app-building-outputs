import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../widgets/details_sheets.dart';
import '../widgets/match_cards.dart';
import '../widgets/refresh_controls.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen>
    with SingleTickerProviderStateMixin {
  late final RefreshProgressController _refresh;

  @override
  void initState() {
    super.initState();
    _refresh = RefreshProgressController(
      vsync: this,
      onCompleted: _handleRefreshCompleted,
    );
  }

  @override
  void dispose() {
    _refresh.dispose();
    super.dispose();
  }

  void _handleRefreshCompleted() {
    if (!mounted) {
      return;
    }
    final AppState app = AppScope.of(context, listen: false);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    app.markRefreshed();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: <Widget>[
              Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: scheme.onInverseSurface,
              ),
              const SizedBox(width: 8),
              const Expanded(child: Text('تم تحديث النتائج')),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppState app = AppScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Match> visibleMatches = app.visibleMatches;
    final bool showFeatured = app.showFeaturedMatch;
    final List<Match> otherMatches = showFeatured
        ? visibleMatches
            .where((Match match) => match.id != app.featuredMatch.id)
            .toList(growable: false)
        : visibleMatches;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('المباريات'),
          actions: <Widget>[
            RefreshActionButton(
              controller: _refresh,
              idleTooltip: 'تحديث النتائج',
              busyTooltip: 'جارٍ تحديث النتائج',
            ),
            IconButton(
              tooltip: 'تصفية حسب الدوري',
              onPressed: () => showLeagueFilterSheet(context),
              icon: Badge.count(
                count: app.leagueFilter == null ? 0 : 1,
                isLabelVisible: app.leagueFilter != null,
                backgroundColor: scheme.tertiary,
                textColor: scheme.onTertiary,
                child: const Icon(Icons.tune_rounded),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverToBoxAdapter(
          child: RefreshProgressBar(
            controller: _refresh,
            semanticsLabel: 'جارٍ تحديث النتائج',
          ),
        ),
        SliverToBoxAdapter(
          child: AppFilterBar(
            items: <AppFilterItem>[
              for (final MatchFilter filter in MatchFilter.values)
                AppFilterItem(
                  label: filter.label,
                  selected: app.matchFilter == filter,
                  onSelected: () => app.setMatchFilter(filter),
                ),
            ],
          ),
        ),
        if (app.leagueFilter != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _ActiveLeagueChip(
                  league: app.leagueFilter!,
                  onRemove: () => app.setLeagueFilter(null),
                ),
              ),
            ),
          ),
        if (visibleMatches.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: <Widget>[
                  Text(
                    _matchCountLabel(visibleMatches.length),
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    'آخر تحديث: ${app.lastUpdatedLabel}',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (showFeatured)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                otherMatches.isEmpty ? 28 : 0,
              ),
              child: FeaturedMatchCard(
                match: app.featuredMatch,
                onOpenDetails: () =>
                    showMatchDetailsSheet(context, app.featuredMatch),
              ),
            ),
          ),
        if (otherMatches.isNotEmpty) ...<Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Text(
                _listTitle(app.matchFilter, showFeatured),
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.separated(
              itemCount: otherMatches.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final Match match = otherMatches[index];
                return MatchCard(
                  match: match,
                  isFavorite: app.isFavorite(match.id),
                  onToggleFavorite: () => app.toggleFavorite(match.id),
                  onOpenDetails: () => showMatchDetailsSheet(context, match),
                );
              },
            ),
          ),
        ],
        if (visibleMatches.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                icon: Icons.event_busy_rounded,
                title: 'لا توجد مباريات مطابقة',
                message:
                    'جرّب تغيير الحالة أو الدوري، أو اعرض جميع المباريات من جديد.',
                actionLabel: 'عرض كل المباريات',
                actionIcon: Icons.restart_alt_rounded,
                onAction: app.clearMatchFilters,
              ),
            ),
          ),
      ],
    );
  }

  String _matchCountLabel(int count) {
    if (count == 1) {
      return 'مباراة واحدة';
    }
    if (count == 2) {
      return 'مباراتان';
    }
    if (count >= 3 && count <= 10) {
      return '$count مباريات';
    }
    return '$count مباراة';
  }

  String _listTitle(MatchFilter filter, bool showFeatured) {
    if (showFeatured) {
      return 'بقية المباريات';
    }
    return switch (filter) {
      MatchFilter.all => 'جميع المباريات',
      MatchFilter.live => 'مباشر الآن',
      MatchFilter.upcoming => 'المباريات القادمة',
      MatchFilter.finished => 'مباريات منتهية',
    };
  }
}

class _ActiveLeagueChip extends StatelessWidget {
  const _ActiveLeagueChip({
    required this.league,
    required this.onRemove,
  });

  final League league;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            league.emoji,
            style: const TextStyle(fontSize: 18, height: 1.0),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              league.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelLarge?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
          IconButton(
            tooltip: 'إزالة تصفية الدوري',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
            color: scheme.onSecondaryContainer,
          ),
        ],
      ),
    );
  }
}

Future<void> showLeagueFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.64,
        minChildSize: 0.46,
        maxChildSize: 0.9,
        snap: true,
        snapSizes: const <double>[0.64],
        snapAnimationDuration: const Duration(milliseconds: 180),
        builder: (BuildContext context, ScrollController scrollController) {
          final AppState app = AppScope.of(context);
          final ColorScheme scheme = Theme.of(context).colorScheme;
          final TextTheme textTheme = Theme.of(context).textTheme;

          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                child: Text(
                  'تصفية حسب الدوري',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Text(
                  'اختر الدوري الذي تريد متابعة مبارياته.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              _LeagueOption(
                label: 'كل الدوريات',
                emoji: '🌍',
                selected: app.leagueFilter == null,
                onTap: () {
                  app.setLeagueFilter(null);
                  Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 8),
              for (final League league in League.values) ...<Widget>[
                _LeagueOption(
                  label: league.label,
                  emoji: league.emoji,
                  selected: app.leagueFilter == league,
                  onTap: () {
                    app.setLeagueFilter(league);
                    Navigator.of(context).pop();
                  },
                ),
                if (league != League.values.last) const SizedBox(height: 8),
              ],
            ],
          );
        },
      );
    },
  );
}

class _LeagueOption extends StatelessWidget {
  const _LeagueOption({
    required this.label,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? scheme.secondaryContainer : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        selected: selected,
        leading: Text(
          emoji,
          style: const TextStyle(fontSize: 22, height: 1.0),
        ),
        title: Text(
          label,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        trailing: Icon(
          selected ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 22,
        ),
        textColor: selected ? scheme.onSecondaryContainer : scheme.onSurface,
        iconColor: selected ? scheme.onSecondaryContainer : scheme.outline,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 12),
      ),
    );
  }
}
