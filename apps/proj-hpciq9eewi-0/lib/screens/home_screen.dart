import 'package:flutter/material.dart';

import '../catalog.dart';
import '../models.dart';
import '../navigation.dart';
import '../podcasts.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/cover_art.dart';
import '../widgets/podcast_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final featured = LibraryCatalog.featured.firstWhere((b) => b.hasAudio);
    final mostRead = LibraryCatalog.mostRead.take(10).toList();
    final novels = [...LibraryCatalog.byCategory('روايات أدبية')]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final audioPicks = [...LibraryCatalog.audiobooks]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final inProgress = state.inProgressBooks;

    final authorCounts = <String, int>{};
    for (final book in LibraryCatalog.books) {
      authorCounts.update(book.author, (v) => v + 1, ifAbsent: () => 1);
    }
    final authors = authorCounts.entries.where((e) => e.value >= 2).toList()
      ..sort((a, b) {
        final count = b.value.compareTo(a.value);
        if (count != 0) return count;
        return a.key.compareTo(b.key);
      });

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            automaticallyImplyLeading: false,
            title: const Text('مكتبتي'),
            actions: [
              IconButton(
                onPressed: () => openSearch(context),
                tooltip: 'البحث في المكتبة',
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting(),
                        style: theme.textTheme.headlineSmall?.copyWith(fontSize: 23),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'اقرأ ما يشبهك، واستمع لما يبقى معك.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                value: '${LibraryCatalog.books.length}',
                                label: 'كتابًا',
                                icon: Icons.menu_book_rounded,
                              ),
                            ),
                            _StatDivider(color: scheme.outlineVariant),
                            Expanded(
                              child: _MiniStat(
                                value: '${LibraryCatalog.audiobooks.length}',
                                label: 'صوتيًا',
                                icon: Icons.headphones_rounded,
                              ),
                            ),
                            _StatDivider(color: scheme.outlineVariant),
                            Expanded(
                              child: _MiniStat(
                                value: '${kPodcasts.length}',
                                label: 'بودكاست',
                                icon: Icons.podcasts_rounded,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _FeaturedCard(book: featured),
                if (inProgress.isNotEmpty) ...[
                  const SectionHeader(
                    title: 'أكمل ما بدأت',
                    subtitle: 'نحفظ لك آخر صفحة قرأتها لتعود إليها مباشرة',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _ContinueCard(
                      book: inProgress.first,
                      progress: state.progressFor(inProgress.first)!,
                    ),
                  ),
                ],
                const SectionHeader(
                  title: 'تصنيفات المكتبة',
                  subtitle: 'اثنا عشر بابًا لكل مزاج قرائي',
                ),
                SizedBox(
                  height: _scaledHeight(context, 138, 44),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: kCategories.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final category = kCategories[index];
                      final count = LibraryCatalog.byCategory(category.name).length;
                      return _CategoryCard(category: category, count: count, index: index);
                    },
                  ),
                ),
                SectionHeader(
                  title: 'الأكثر قراءة',
                  subtitle: 'العناوين التي تتقاسمها المكتبة هذا الموسم',
                  actionLabel: 'عرض الكل',
                  onAction: () => openCollection(
                    context,
                    title: 'الأكثر قراءة',
                    subtitle: 'العناوين الأكثر طلبًا في مكتبتي',
                    books: mostRead,
                  ),
                ),
                SizedBox(
                  height: _bookCarouselHeight(context),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: mostRead.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final book = mostRead[index];
                      return BookCard(
                        book: book,
                        width: 134,
                        onTap: () => openBookDetails(context, book),
                        onPlay: book.hasAudio ? () => playBookAudio(context, book) : null,
                      );
                    },
                  ),
                ),
                SectionHeader(
                  title: 'روايات لا تُنسى',
                  subtitle: 'من كلاسيكيات الأدب العربي إلى رواياته الحديثة',
                  actionLabel: 'كل الروايات',
                  onAction: () => openCollection(
                    context,
                    title: 'روايات أدبية',
                    subtitle: kCategories.first.subtitle,
                    books: novels,
                  ),
                ),
                SizedBox(
                  height: _bookCarouselHeight(context),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: novels.length > 12 ? 12 : novels.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final book = novels[index];
                      return BookCard(
                        book: book,
                        width: 134,
                        onTap: () => openBookDetails(context, book),
                        onPlay: book.hasAudio ? () => playBookAudio(context, book) : null,
                      );
                    },
                  ),
                ),
                SectionHeader(
                  title: 'استمع في الطريق',
                  subtitle: 'كتب صوتية كاملة بصوت هادئ',
                  actionLabel: 'كل الصوتيات',
                  onAction: () => state.setTab(2),
                ),
                SizedBox(
                  height: _bookCarouselHeight(context),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: audioPicks.length > 10 ? 10 : audioPicks.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final book = audioPicks[index];
                      return BookCard(
                        book: book,
                        width: 134,
                        onTap: () => openBookDetails(context, book),
                        onPlay: () => playBookAudio(context, book),
                      );
                    },
                  ),
                ),
                SectionHeader(
                  title: 'بودكاست مختار',
                  subtitle: 'حوارات وأصوات عربية في الأدب والفكر والحياة',
                  actionLabel: 'كل البودكاست',
                  onAction: () => state.setTab(2),
                ),
                SizedBox(
                  height: _scaledHeight(context, 154, 40),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: kPodcasts.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final podcast = kPodcasts[index];
                      return PodcastCard(
                        podcast: podcast,
                        onTap: () => openPodcast(context, podcast),
                      );
                    },
                  ),
                ),
                const SectionHeader(
                  title: 'مؤلفون في الضوء',
                  subtitle: 'أصوات صنعت ذاكرة القراءة العربية',
                ),
                SizedBox(
                  height: _scaledHeight(context, 144, 42),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: authors.length > 12 ? 12 : authors.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final entry = authors[index];
                      return _AuthorCircle(name: entry.key, count: entry.value, seed: index);
                    },
                  ),
                ),
                _FooterMark(scheme: scheme),
                const SizedBox(height: 34),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير، أيها القارئ';
    return 'مساء الخير، أيها القارئ';
  }

  double _scaledHeight(BuildContext context, double base, double extra) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return base + (scale - 1) * extra;
  }

  double _bookCarouselHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return 300 + (scale - 1) * 88;
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: color.withValues(alpha: 0.5));
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label, required this.icon});

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: scheme.primary),
            const SizedBox(width: 5),
            Text(
              value,
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 21, fontWeight: FontWeight.w800, height: 1.1),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 11.5),
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final palette = kCoverPalettes[book.paletteIndex];
    final progress = state.progressFor(book);
    final completed = state.isCompleted(book);
    final label = completed
        ? 'أعد القراءة'
        : (progress != null && progress.pageIndex > 0 ? 'تابع القراءة' : 'اقرأ الآن');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color.alphaBlend(palette.b.withValues(alpha: 0.55), scheme.surfaceContainer),
            scheme.surfaceContainer,
          ],
        ),
        border: Border.all(color: palette.accent.withValues(alpha: 0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -55,
            left: -35,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.accent.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: SurfaceChip(
                        icon: Icons.auto_awesome_rounded,
                        label: 'اختيار المكتبة',
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.star_rounded, size: 18, color: kGold),
                    const SizedBox(width: 4),
                    Text(
                      book.rating.toStringAsFixed(1),
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(fontSize: 22, height: 1.3),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            book.author,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            book.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontSize: 12.5,
                              height: 1.65,
                            ),
                          ),
                          const SizedBox(height: 11),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              SurfaceChip(
                                icon: Icons.menu_book_rounded,
                                label: '${book.pages} صفحة',
                              ),
                              if (book.hasAudio)
                                SurfaceChip(
                                  icon: Icons.headphones_rounded,
                                  label: formatMinutes(book.audioMinutes),
                                  color: scheme.secondary,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    BookCover(book, width: 114, radius: 16),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: () {
                          state.selectionHaptic();
                          startReading(context, book, restart: completed);
                        },
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(label),
                        ),
                      ),
                    ),
                    if (book.hasAudio) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: () => playBookAudio(context, book),
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          label: const FittedBox(fit: BoxFit.scaleDown, child: Text('استمع')),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.book, required this.progress});

  final Book book;
  final ReadingProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => startReading(context, book),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BookCover(book, width: 56, radius: 12),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 9),
                    ThinProgress(value: progress.fraction, height: 5),
                    const SizedBox(height: 7),
                    Text(
                      'توقفت عند الصفحة ${progress.pageIndex + 1} من ${progress.totalPages}  •  ${progress.percent}%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back_rounded, color: scheme.primary, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.count, required this.index});

  final CategoryInfo category;
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = kCoverPalettes[(index * 3 + 1) % kCoverPalettes.length];
    return SizedBox(
      width: 122,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color.alphaBlend(palette.b.withValues(alpha: 0.5), scheme.surfaceContainer),
                scheme.surfaceContainer,
              ],
            ),
            border: Border.all(color: palette.accent.withValues(alpha: 0.22)),
          ),
          child: InkWell(
            onTap: () => openCollection(
              context,
              title: category.name,
              subtitle: category.subtitle,
              books: LibraryCatalog.byCategory(category.name),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(categoryIcon(category.name), size: 19, color: palette.accent),
                  ),
                  const Spacer(),
                  Text(
                    category.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$count ${count == 1 ? 'كتاب' : 'كتب'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 10.5,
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

class _AuthorCircle extends StatelessWidget {
  const _AuthorCircle({required this.name, required this.count, required this.seed});

  final String name;
  final int count;
  final int seed;

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts.first.substring(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = kCoverPalettes[(seed * 5 + 3) % kCoverPalettes.length];
    return SizedBox(
      width: 84,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openCollection(
          context,
          title: name,
          subtitle: '$count أعمال في مكتبتي',
          books: LibraryCatalog.byAuthor(name),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [palette.b, palette.a],
                  ),
                  border: Border.all(color: palette.accent.withValues(alpha: 0.5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: palette.b.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count أعمال',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterMark extends StatelessWidget {
  const _FooterMark({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Icon(Icons.auto_stories_rounded, color: scheme.primary, size: 28),
            const SizedBox(height: 8),
            Text('مكتبتي', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'قراءة، استماع، واكتشاف بلا نهاية.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
