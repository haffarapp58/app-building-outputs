import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/details_sheets.dart';
import '../widgets/match_cards.dart';
import '../widgets/news_cards.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.onExplore,
  });

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final AppState app = AppScope.of(context);
    final List<Match> favoriteMatches = app.favoriteMatches;
    final List<NewsArticle> savedArticles = app.savedArticles;
    final bool isEmpty = favoriteMatches.isEmpty && savedArticles.isEmpty;

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('المفضلة')),
        if (isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                icon: Icons.bookmarks_rounded,
                title: 'لا يوجد شيء محفوظ بعد',
                message:
                    'احفظ المباريات التي تهمك والأخبار التي تريد قراءتها لاحقًا، وستجدها هنا.',
                actionLabel: 'استكشف المباريات',
                actionIcon: Icons.sports_soccer_rounded,
                onAction: onExplore,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (favoriteMatches.isNotEmpty) ...<Widget>[
                    _FavoritesSectionHeader(
                      icon: Icons.sports_soccer_rounded,
                      title: 'المباريات المحفوظة',
                      count: favoriteMatches.length,
                    ),
                    const SizedBox(height: 12),
                    for (int index = 0;
                        index < favoriteMatches.length;
                        index++) ...<Widget>[
                      if (index > 0) const SizedBox(height: 12),
                      MatchCard(
                        match: favoriteMatches[index],
                        isFavorite: app.isFavorite(favoriteMatches[index].id),
                        onToggleFavorite: () =>
                            app.toggleFavorite(favoriteMatches[index].id),
                        onOpenDetails: () => showMatchDetailsSheet(
                          context,
                          favoriteMatches[index],
                        ),
                      ),
                    ],
                    if (savedArticles.isNotEmpty) const SizedBox(height: 28),
                  ],
                  if (savedArticles.isNotEmpty) ...<Widget>[
                    _FavoritesSectionHeader(
                      icon: Icons.newspaper_rounded,
                      title: 'الأخبار المحفوظة',
                      count: savedArticles.length,
                    ),
                    const SizedBox(height: 12),
                    for (int index = 0;
                        index < savedArticles.length;
                        index++) ...<Widget>[
                      if (index > 0) const SizedBox(height: 12),
                      NewsCard(
                        article: savedArticles[index],
                        onOpen: () => showArticleSheet(
                          context,
                          savedArticles[index],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FavoritesSectionHeader extends StatelessWidget {
  const _FavoritesSectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppSemanticColors semantic = context.semanticColors;

    return Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: semantic.successContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 21, color: semantic.onSuccessContainer),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
