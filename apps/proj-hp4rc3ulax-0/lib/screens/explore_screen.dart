import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/seed_data.dart';
import '../models/lens_models.dart';
import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import '../utils/formatters.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/follow_button.dart';
import '../widgets/photo_art.dart';
import '../widgets/post_card.dart';
import '../widgets/skeleton.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _searchController.text = LensScope.read(context).searchQuery;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters(LensState state) {
    _searchController.clear();
    state.clearExploreFilters();
  }

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Post> results = state.explorePosts;

    if (state.isBooting) {
      return const _ExploreLoading();
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('استكشف', style: text.displaySmall),
                const SizedBox(height: 2),
                Text(
                  'اعثر على عدسة تشبهك، أو مزاج لم تجربه بعد',
                  style:
                      text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _searchController,
              onChanged: state.setSearchQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن لحظة أو مبدع',
                prefixIcon:
                    Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'مسح البحث',
                        onPressed: () {
                          _searchController.clear();
                          state.setSearchQuery('');
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
              itemCount: exploreCategories.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final String category = exploreCategories[index];
                final bool selected = state.activeCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  showCheckmark: true,
                  checkmarkColor: scheme.onPrimaryContainer,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    state.setCategory(category);
                  },
                  selectedColor: scheme.primaryContainer,
                  backgroundColor: scheme.surface,
                  side: BorderSide(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 1.4 : 1,
                  ),
                  shape: const StadiumBorder(),
                  labelStyle: TextStyle(
                    color:
                        selected ? scheme.onPrimaryContainer : scheme.onSurface,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: results.isEmpty
                ? LensEmptyState(
                    icon: Icons.search_off_rounded,
                    emoji: '🔎',
                    title: 'لم نجد لحظة بهذا الوصف',
                    message:
                        'جرّب كلمة أبسط أو أزل التصفية، فالمجتمع يخبئ لك الكثير.',
                    actionLabel: 'مسح البحث والتصفية',
                    onAction: () => _clearFilters(state),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 128),
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    children: <Widget>[
                      _CreatorsStrip(state: state),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'لحظات من المجتمع',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleLarge,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '${formatCount(results.length)} لحظة',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: text.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _MasonryGrid(posts: results),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CreatorsStrip extends StatelessWidget {
  const _CreatorsStrip({required this.state});

  final LensState state;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Creator> creators = state.creators
        .where((Creator creator) => creator.id != state.currentUserIdValue)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'مبدعون في الضوء',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'اكتشف عدساتهم',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style:
                      text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 184,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: creators.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int index) {
              final Creator creator = creators[index];
              return Container(
                width: 188,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(LensTokens.r20),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        LensAvatar(
                            creator: creator,
                            size: 46,
                            showRing: true,
                            ringColor: scheme.outlineVariant),
                        const Spacer(),
                        Icon(
                          Icons.camera_outlined,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      creator.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge,
                    ),
                    Text(
                      creator.handle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                    const Spacer(),
                    FollowPill(creatorId: creator.id),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MasonryGrid extends StatelessWidget {
  const _MasonryGrid({required this.posts});

  final List<Post> posts;

  double _aspectFor(int index) {
    switch (index % 5) {
      case 0:
        return 0.72;
      case 1:
        return 0.88;
      case 2:
        return 0.96;
      case 3:
        return 0.78;
      default:
        return 0.9;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> left = <Widget>[];
    final List<Widget> right = <Widget>[];

    for (int i = 0; i < posts.length; i++) {
      final Widget tile = Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _ExploreTile(post: posts[i], aspectRatio: _aspectFor(i)),
      );
      if (i.isEven) {
        left.add(tile);
      } else {
        right.add(tile);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: Column(children: left)),
          const SizedBox(width: 12),
          Expanded(child: Column(children: right)),
        ],
      ),
    );
  }
}

class _ExploreTile extends StatelessWidget {
  const _ExploreTile({required this.post, required this.aspectRatio});

  final Post post;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final Creator creator = state.creatorById(post.creatorId);
    const Color cream = Color(0xFFFFF8F2);

    return Semantics(
      button: true,
      label: '${post.title} من ${creator.name}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            showPostSheet(context, post.id);
          },
          borderRadius: BorderRadius.circular(LensTokens.r20),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(LensTokens.r20),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  PhotoArt(scene: post.scene, showEmoji: false),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Colors.black.withValues(alpha: 0.32),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.86),
                        ],
                        stops: const <double>[0, 0.36, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: ExcludeSemantics(
                      child: Text(
                        post.scene.emoji,
                        style: const TextStyle(fontSize: 18, height: 1),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.36),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        post.category,
                        style: const TextStyle(
                          color: cream,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          post.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: cream,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: <Widget>[
                            LensAvatar(creator: creator, size: 24),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                creator.name.split(' ').first,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: cream.withValues(alpha: 0.9),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.favorite_rounded,
                              size: 12,
                              color: Color(0xFFFFB4A1),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              formatCount(post.likes),
                              style: const TextStyle(
                                color: cream,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ],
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

class _ExploreLoading extends StatelessWidget {
  const _ExploreLoading();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SkeletonBlock(width: 120, height: 30, radius: 8),
            const SizedBox(height: 8),
            const SkeletonBlock(width: 232, height: 12, radius: 6),
            const SizedBox(height: 20),
            SkeletonBlock(
              height: 54,
              radius: 16,
              color: scheme.surfaceContainerHigh,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 5,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  return SkeletonBlock(
                    width: index == 0 ? 58 : 74,
                    radius: 18,
                    color: scheme.surfaceContainerHigh,
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        AspectRatio(
                          aspectRatio: 0.76,
                          child: SkeletonBlock(radius: 24),
                        ),
                        SizedBox(height: 12),
                        AspectRatio(
                          aspectRatio: 0.94,
                          child: SkeletonBlock(radius: 24),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        AspectRatio(
                          aspectRatio: 0.9,
                          child: SkeletonBlock(radius: 24),
                        ),
                        SizedBox(height: 12),
                        AspectRatio(
                          aspectRatio: 0.74,
                          child: SkeletonBlock(radius: 24),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
