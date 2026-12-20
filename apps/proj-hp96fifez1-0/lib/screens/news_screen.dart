import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../widgets/details_sheets.dart';
import '../widgets/news_cards.dart';
import '../widgets/refresh_controls.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen>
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
              const Expanded(child: Text('تم تحديث الأخبار')),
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
    final List<NewsArticle> visibleArticles = app.visibleArticles;
    final bool showFeatured = app.showFeaturedArticle;
    final NewsArticle featured = app.featuredArticle;
    final List<NewsArticle> otherArticles = showFeatured
        ? visibleArticles
            .where((NewsArticle article) => article.id != featured.id)
            .toList(growable: false)
        : visibleArticles;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('الأخبار'),
          actions: <Widget>[
            RefreshActionButton(
              controller: _refresh,
              idleTooltip: 'تحديث الأخبار',
              busyTooltip: 'جارٍ تحديث الأخبار',
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverToBoxAdapter(
          child: RefreshProgressBar(
            controller: _refresh,
            semanticsLabel: 'جارٍ تحديث الأخبار',
          ),
        ),
        SliverToBoxAdapter(
          child: AppFilterBar(
            items: <AppFilterItem>[
              AppFilterItem(
                label: 'الكل',
                selected: app.newsCategory == null,
                onSelected: () => app.setNewsCategory(null),
              ),
              for (final NewsCategory category in NewsCategory.values)
                AppFilterItem(
                  label: category.label,
                  selected: app.newsCategory == category,
                  onSelected: () => app.setNewsCategory(category),
                ),
            ],
          ),
        ),
        if (visibleArticles.isNotEmpty)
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
                    _newsCountLabel(visibleArticles.length),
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
                otherArticles.isEmpty ? 28 : 0,
              ),
              child: FeaturedNewsCard(
                article: featured,
                onRead: () => showArticleSheet(context, featured),
              ),
            ),
          ),
        if (otherArticles.isNotEmpty) ...<Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Text(
                _sectionTitle(app.newsCategory, showFeatured),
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
              itemCount: otherArticles.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final NewsArticle article = otherArticles[index];
                return NewsCard(
                  article: article,
                  onOpen: () => showArticleSheet(context, article),
                );
              },
            ),
          ),
        ],
        if (visibleArticles.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                icon: Icons.article_outlined,
                title: 'لا توجد أخبار في هذا التصنيف',
                message:
                    'اختر تصنيفًا آخر أو عد إلى جميع الأخبار لمتابعة آخر المستجدات.',
                actionLabel: 'عرض كل الأخبار',
                actionIcon: Icons.restart_alt_rounded,
                onAction: () => app.setNewsCategory(null),
              ),
            ),
          ),
      ],
    );
  }

  String _newsCountLabel(int count) {
    if (count == 1) {
      return 'خبر واحد';
    }
    if (count == 2) {
      return 'خبران';
    }
    if (count >= 3 && count <= 10) {
      return '$count أخبار';
    }
    return '$count خبرًا';
  }

  String _sectionTitle(NewsCategory? category, bool showFeatured) {
    if (category == null) {
      return showFeatured ? 'المزيد من الأخبار' : 'أحدث الأخبار';
    }
    return category.sectionTitle;
  }
}
