import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/dev_post.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../theme/motion.dart';
import '../utils/format.dart';
import '../widgets/brand_mark.dart';
import '../widgets/content_cards.dart';
import '../widgets/states.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpen,
    required this.onCompose,
  });

  final ValueChanged<String> onOpen;
  final VoidCallback onCompose;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void scrollToTop() {
    if (!_scrollController.hasClients) return;
    final duration = reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
    _scrollController.animateTo(
      0,
      duration: duration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final visible = store.feedItems;
    final loading = store.isLoading;
    final hasError = store.loadError != null;

    DevPost? featuredPost;
    if (!loading && !hasError && store.feedFilter != FeedFilter.post) {
      for (final post in visible) {
        if (post.isFeatured) {
          featuredPost = post;
          break;
        }
      }
    }

    final rest = featuredPost == null
        ? visible
        : visible.where((post) => post.id != featuredPost!.id).toList();
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 124;

    final children = <Widget>[
      const _HomeHeader(),
      const SizedBox(height: 24),
      const _HomeHero(),
      const SizedBox(height: 22),
      _FilterBar(
        selected: store.feedFilter,
        loading: loading,
        totalCount: store.items.length,
        codeCount: store.countOf(ContentKind.code),
        postCount: store.countOf(ContentKind.post),
        onChanged: store.setFeedFilter,
      ),
      const SizedBox(height: 20),
    ];

    if (loading) {
      children.add(const FeedSkeleton(includeHero: true, count: 2));
    } else if (hasError) {
      children.add(ErrorState(onRetry: store.load));
    } else if (visible.isEmpty) {
      children.add(
        EmptyState(
          icon: Icons.explore_off_rounded,
          title: 'لا شيء هنا بعد',
          message: 'جرّب تصنيفاً آخر، أو شارك أول كود أو مشاركة لتفتح الحديث.',
          actionLabel: 'شارك الآن',
          onAction: widget.onCompose,
          tone: 2,
        ),
      );
    } else {
      if (featuredPost != null) {
        children.add(
          CodeCard(
            key: ValueKey('featured-${featuredPost.id}'),
            post: featuredPost,
            featured: true,
            onOpen: () => widget.onOpen(featuredPost!.id),
            onLike: () => store.toggleLike(featuredPost!.id),
            onSave: () => store.toggleSave(featuredPost!.id),
          ),
        );
        if (rest.isNotEmpty) {
          children.add(const SizedBox(height: 24));
        }
      }

      if (rest.isNotEmpty) {
        children.add(
          _SectionLabel(
            title: featuredPost != null
                ? 'أحدث ما وصل'
                : store.feedFilter == FeedFilter.post
                    ? 'أحدث المشاركات'
                    : 'أكواد مختارة',
          ),
        );
        children.add(const SizedBox(height: 12));

        for (var i = 0; i < rest.length; i++) {
          final post = rest[i];
          children.add(
            post.isCode
                ? CodeCard(
                    key: ValueKey(post.id),
                    post: post,
                    onOpen: () => widget.onOpen(post.id),
                    onLike: () => store.toggleLike(post.id),
                    onSave: () => store.toggleSave(post.id),
                  )
                : PostCard(
                    key: ValueKey(post.id),
                    post: post,
                    onOpen: () => widget.onOpen(post.id),
                    onLike: () => store.toggleLike(post.id),
                    onSave: () => store.toggleSave(post.id),
                  ),
          );
          if (i != rest.length - 1) {
            children.add(const SizedBox(height: 16));
          }
        }
      }
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding),
        children: children,
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: BrandLockup()),
      ],
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -10,
          top: -28,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Text(
                '</>',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontFamilyFallback: const ['Courier New', 'Courier'],
                  fontSize: 108,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: p.accent.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'أفكار تبدأ '),
                    TextSpan(
                      text: 'بسطر',
                      style: TextStyle(color: p.accent),
                    ),
                    TextSpan(
                      text: '.',
                      style: TextStyle(color: p.accent),
                    ),
                  ],
                ),
                style: t.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'كود مختصر يوفّر وقتك، أو رأي صادق يفتح نقاشاً. شاركهما مع من يفهم اللغة.',
                style: t.bodyLarge?.copyWith(
                  color: p.inkMuted,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.loading,
    required this.totalCount,
    required this.codeCount,
    required this.postCount,
    required this.onChanged,
  });

  final FeedFilter selected;
  final bool loading;
  final int totalCount;
  final int codeCount;
  final int postCount;
  final ValueChanged<FeedFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final entries = <(FeedFilter, String, int)>[
      (FeedFilter.all, 'الكل', totalCount),
      (FeedFilter.code, 'أكواد', codeCount),
      (FeedFilter.post, 'مشاركات', postCount),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _FilterPill(
              label: entries[i].$2,
              count: loading ? null : entries[i].$3,
              selected: selected == entries[i].$1,
              onTap: () {
                if (selected == entries[i].$1) return;
                HapticFeedback.selectionClick();
                onChanged(entries[i].$1);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final foreground = selected ? p.background : p.ink;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.ink : p.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? p.ink : p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Icon(
                      Icons.check_circle_rounded,
                      size: 17,
                      color: p.background,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: t.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? p.background.withValues(alpha: 0.16)
                            : p.surfaceMuted,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        arabicDigits(count!),
                        style: t.labelSmall?.copyWith(
                          color: selected ? p.background : p.inkMuted,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: t.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: p.line)),
      ],
    );
  }
}
