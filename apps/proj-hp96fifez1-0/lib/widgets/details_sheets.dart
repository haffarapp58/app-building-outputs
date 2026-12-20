import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import 'common.dart';

Future<void> showMatchDetailsSheet(BuildContext context, Match match) {
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const <double>[0.64, 0.86],
        snapAnimationDuration: const Duration(milliseconds: 180),
        builder: (BuildContext context, ScrollController scrollController) {
          return _MatchDetailsBody(
            match: match,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

Future<void> showArticleSheet(BuildContext context, NewsArticle article) {
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.62,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const <double>[0.72, 0.88],
        snapAnimationDuration: const Duration(milliseconds: 180),
        builder: (BuildContext context, ScrollController scrollController) {
          return _ArticleSheetBody(
            article: article,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _MatchDetailsBody extends StatelessWidget {
  const _MatchDetailsBody({
    required this.match,
    required this.scrollController,
  });

  final Match match;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final AppState app = AppScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isFavorite = app.isFavorite(match.id);
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        LeagueMark(league: match.league, size: 32),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            match.league.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  MatchStatusPill(match: match),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _SheetTeam(team: match.homeTeam)),
                    SizedBox(width: 96, child: _SheetScore(match: match)),
                    Expanded(child: _SheetTeam(team: match.awayTeam)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.stadium_rounded,
                            label: 'الملعب',
                            value: match.venue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.live_tv_rounded,
                            label: 'النقل',
                            value: match.channel,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule_rounded,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            match.scheduleLabel,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (match.status == MatchStatus.upcoming) ...<Widget>[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.event_available_rounded,
                        color: scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'لم تبدأ المباراة بعد. احفظها في مفضلتك لتعود إليها بسهولة.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (match.events.isNotEmpty) ...<Widget>[
                const SizedBox(height: 24),
                _SheetSectionTitle(title: 'أحداث المباراة'),
                const SizedBox(height: 12),
                for (final MatchEvent event in match.events)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _EventRow(event: event),
                  ),
              ],
              if (match.stats != null) ...<Widget>[
                SizedBox(height: match.events.isEmpty ? 24 : 10),
                _SheetSectionTitle(title: 'إحصائيات المباراة'),
                const SizedBox(height: 12),
                _StatsCard(stats: match.stats!),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 12 + bottomInset),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => app.toggleFavorite(match.id),
              icon: Icon(
                isFavorite
                    ? Icons.bookmark_remove_rounded
                    : Icons.bookmark_add_rounded,
              ),
              label: Text(
                isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetTeam extends StatelessWidget {
  const _SheetTeam({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      children: <Widget>[
        TeamBadge(team: team, size: 56),
        const SizedBox(height: 10),
        Text(
          team.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(color: scheme.onSurface),
        ),
      ],
    );
  }
}

class _SheetScore extends StatelessWidget {
  const _SheetScore({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isUpcoming = match.status == MatchStatus.upcoming;

    return Column(
      children: <Widget>[
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            match.scoreLabel,
            maxLines: 1,
            style: textTheme.displaySmall?.copyWith(
              color: isUpcoming ? scheme.primary : scheme.onSurface,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          match.centerSubtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SheetSectionTitle extends StatelessWidget {
  const _SheetSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final MatchEvent event;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 46,
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            "${event.minute}'",
            style: textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: _EventMark(type: event.type),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                event.teamName,
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                event.description,
                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EventMark extends StatelessWidget {
  const _EventMark({required this.type});

  final MatchEventType type;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    late final Widget mark;

    switch (type) {
      case MatchEventType.goal:
        mark = Icon(
          Icons.sports_soccer_rounded,
          size: 22,
          color: scheme.onSurface,
        );
      case MatchEventType.yellowCard:
        mark = Container(
          width: 16,
          height: 22,
          decoration: BoxDecoration(
            color: const Color(0xFFF2C94C),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
        );
      case MatchEventType.redCard:
        mark = Container(
          width: 16,
          height: 22,
          decoration: BoxDecoration(
            color: scheme.error,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      case MatchEventType.substitution:
        mark = Icon(
          Icons.swap_horiz_rounded,
          size: 22,
          color: scheme.onSurface,
        );
    }

    return Semantics(
      label: type.label,
      child: SizedBox(width: 22, child: Center(child: mark)),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});

  final MatchStats stats;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Widget> rows = <Widget>[
      _StatRow(
        label: 'الاستحواذ',
        homeValue: '${stats.homePossession}%',
        awayValue: '${stats.awayPossession}%',
        homeShare: stats.homePossession,
        awayShare: stats.awayPossession,
      ),
      _StatRow(
        label: 'التسديدات',
        homeValue: '${stats.homeShots}',
        awayValue: '${stats.awayShots}',
        homeShare: stats.homeShots,
        awayShare: stats.awayShots,
      ),
      _StatRow(
        label: 'على المرمى',
        homeValue: '${stats.homeOnTarget}',
        awayValue: '${stats.awayOnTarget}',
        homeShare: stats.homeOnTarget,
        awayShare: stats.awayOnTarget,
      ),
      _StatRow(
        label: 'الركنيات',
        homeValue: '${stats.homeCorners}',
        awayValue: '${stats.awayCorners}',
        homeShare: stats.homeCorners,
        awayShare: stats.awayCorners,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < rows.length; index++) ...<Widget>[
            if (index > 0) const SizedBox(height: 14),
            rows[index],
          ],
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.homeValue,
    required this.awayValue,
    required this.homeShare,
    required this.awayShare,
  });

  final String label;
  final String homeValue;
  final String awayValue;
  final int homeShare;
  final int awayShare;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int homeFlex = homeShare > 0 ? homeShare : 1;
    final int awayFlex = awayShare > 0 ? awayShare : 1;

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                homeValue,
                maxLines: 1,
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              label,
              maxLines: 1,
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            Expanded(
              child: Text(
                awayValue,
                maxLines: 1,
                textAlign: TextAlign.end,
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              flex: homeFlex,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: awayFlex,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ArticleSheetBody extends StatelessWidget {
  const _ArticleSheetBody({
    required this.article,
    required this.scrollController,
  });

  final NewsArticle article;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final AppState app = AppScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool saved = app.isArticleSaved(article.id);
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: <Widget>[
              Container(
                height: 150,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  article.emoji,
                  style: const TextStyle(fontSize: 64, height: 1.0),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  CategoryPill(label: article.category.label),
                  Text(
                    '${article.readMinutes} دقائق قراءة',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                article.title,
                style: textTheme.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                article.summary,
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${article.source} • ${article.timeLabel}',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Divider(),
              ),
              for (final String paragraph in article.paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    paragraph,
                    style: textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurface,
                      height: 1.8,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'هذا المحتوى تجريبي لغرض عرض التطبيق فقط.',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 12 + bottomInset),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => app.toggleSavedArticle(article.id),
              icon: Icon(
                saved
                    ? Icons.bookmark_remove_rounded
                    : Icons.bookmark_add_rounded,
              ),
              label: Text(saved ? 'إزالة من المحفوظات' : 'حفظ الخبر'),
            ),
          ),
        ),
      ],
    );
  }
}
