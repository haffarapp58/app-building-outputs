import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/audio_tiles.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';
import 'book_detail_screen.dart';
import 'category_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenLibrary,
    required this.onOpenListen,
  });

  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenListen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final lastRead = appState.lastReadBook;
        final featured = kBooks.where((b) => b.rating >= 4.6).take(14).toList();
        final novels = kBooks
            .where((b) => b.category == 'روايات' && b.id != lastRead?.id)
            .take(12)
            .toList();

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: OrbBackground(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF4A3610), Color(0xFFD9A441)],
                          ),
                        ),
                        child: Icon(
                          Icons.auto_stories_rounded,
                          color: scheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مكتبة الأدب العربي',
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            Text(
                              'اقرأ، استمع، واكتشف كنوز العربية',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'بحث',
                        onPressed: () => openSearch(context),
                        icon: const Icon(Icons.search_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SearchPill(onTap: () => openSearch(context)),
                  const SizedBox(height: 22),

                  // Continue reading / start reading card.
                  if (lastRead != null)
                    _ContinueCard(book: lastRead)
                  else
                    _StartCard(onExplore: onOpenLibrary),
                  const SizedBox(height: 26),

                  SectionHeader(
                    title: 'تصنيفات المكتبة',
                    actionLabel: 'المكتبة',
                    onAction: onOpenLibrary,
                  ),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kCategories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => _CategoryShortcut(
                        category: kCategories[i],
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),

                  SectionHeader(
                    title: 'مختارات تستحق القراءة',
                    actionLabel: 'المزيد',
                    onAction: onOpenLibrary,
                  ),
                  SizedBox(
                    height: 262,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, i) => BookCoverTile(
                        book: featured[i],
                        width: 128,
                        onTap: () => openBookDetail(context, featured[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),

                  SectionHeader(
                    title: 'روايات لا تُفوَّت',
                    actionLabel: 'المزيد',
                    onAction: onOpenLibrary,
                  ),
                  SizedBox(
                    height: 262,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: novels.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, i) => BookCoverTile(
                        book: novels[i],
                        width: 128,
                        onTap: () => openBookDetail(context, novels[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),

                  SectionHeader(
                    title: 'استمع الآن',
                    actionLabel: 'كل الكتب الصوتية',
                    onAction: onOpenListen,
                  ),
                  SizedBox(
                    height: 216,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kAudiobooks.take(6).length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, i) {
                        final a = kAudiobooks[i];
                        return _AudioShelfCard(audiobook: a);
                      },
                    ),
                  ),
                  const SizedBox(height: 26),

                  SectionHeader(
                    title: 'بودكاست ثقافي وأدبي',
                    actionLabel: 'كل الحلقات',
                    onAction: onOpenListen,
                  ),
                  for (final episode in kPodcasts.take(3)) ...[
                    PodcastTile(episode: episode),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'معًا نُبقي الكلمة العربية حيّة',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryShortcut extends StatelessWidget {
  const _CategoryShortcut({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = coverPaletteFor('cat-$category', category);
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CategoryScreen(category: category)),
      ),
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(palette[0]), Color(palette[1])],
                ),
              ),
              child: Icon(
                categoryIcon(category),
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = appState.progressOf(book.id);
    final fraction = progress?.fraction ?? 0;
    final completed = appState.isCompleted(book.id);
    final palette = coverPaletteFor(book.id, book.category);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: scheme.surfaceContainer,
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          CoverArt(
            title: book.title,
            category: book.category,
            seedKey: book.id,
            width: 66,
            height: 92,
            radius: 12,
            elevated: false,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: completed
                            ? scheme.secondary
                            : Color(palette[1]),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      completed ? 'أتممت هذا الكتاب' : 'متابعة القراءة',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                BookProgressBar(value: fraction),
                const SizedBox(height: 6),
                Text(
                  completed
                      ? 'مكتمل 100%'
                      : 'وصلت إلى ${(fraction * 100).round()}% · آخر صفحة محفوظة',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: completed ? 'إعادة القراءة' : 'تابع القراءة',
            onPressed: () => openReader(context, book),
            icon: Icon(
              completed ? Icons.replay_rounded : Icons.play_arrow_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            scheme.primaryContainer,
            scheme.surfaceContainer,
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ابدأ رحلتك مع ${kBooks.length} كتابًا',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'روايات وأدب وفلسفة وتاريخ وعلم نفس، نص كامل واستماع ممتع.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: onExplore,
                  icon: const Icon(Icons.auto_stories_rounded),
                  label: const Text('تصفّح المكتبة'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.local_library_rounded,
              size: 64, color: scheme.primary.withValues(alpha: 0.85)),
        ],
      ),
    );
  }
}

class _AudioShelfCard extends StatelessWidget {
  const _AudioShelfCard({required this.audiobook});

  final Audiobook audiobook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 142,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () =>
            openPlayer(context, PlayerTrack.fromAudiobook(audiobook)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AudioArt(
              title: audiobook.title,
              category: audiobook.category,
              seedKey: audiobook.id,
              size: 142,
              radius: 22,
              icon: Icons.headphones_rounded,
            ),
            const SizedBox(height: 8),
            Text(
              audiobook.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              audiobook.narrator,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
