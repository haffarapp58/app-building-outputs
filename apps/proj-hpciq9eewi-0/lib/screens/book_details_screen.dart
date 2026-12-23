import 'package:flutter/material.dart';

import '../catalog.dart';
import '../content.dart';
import '../models.dart';
import '../navigation.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/cover_art.dart';
import '../widgets/download_sheet.dart';
import '../widgets/shelf_sheet.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.book});

  final Book book;

  List<Book> _relatedBooks() {
    final result = <Book>[];
    void add(Book candidate) {
      if (candidate.title == book.title) return;
      if (result.any((b) => b.title == candidate.title)) return;
      result.add(candidate);
    }

    final sameCategory = [...LibraryCatalog.byCategory(book.category)]
      ..sort((a, b) {
        final rating = b.rating.compareTo(a.rating);
        if (rating != 0) return rating;
        return b.readers.compareTo(a.readers);
      });
    for (final candidate in sameCategory) {
      add(candidate);
    }
    final sameAuthor = [...LibraryCatalog.byAuthor(book.author)]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    for (final candidate in sameAuthor) {
      add(candidate);
    }
    for (final candidate in LibraryCatalog.featured) {
      add(candidate);
    }
    return result.take(10).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = kCoverPalettes[book.paletteIndex];
    final pages = buildReaderPages(book);
    final chapterEntries = <MapEntry<int, ReaderPage>>[];
    for (var i = 0; i < pages.length; i++) {
      if (pages[i].chapterStart) chapterEntries.add(MapEntry(i, pages[i]));
    }
    final progress = state.progressFor(book);
    final completed = state.isCompleted(book);
    final favorite = state.isFavorite(book.title);
    final inAnyShelf = state.shelves.any((shelf) => shelf.books.contains(book.title));
    final downloadingText = state.isDownloading(book.title, audio: false);
    final downloadingAudio = state.isDownloading(book.title, audio: true);
    final downloading = downloadingText || downloadingAudio;
    final fullyDownloaded = state.isFullyDownloaded(book);
    final related = _relatedBooks();
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final relatedHeight = 300 + (scale - 1) * 88;

    final startLabel = completed
        ? 'إعادة القراءة'
        : (progress != null && progress.pageIndex > 0 ? 'متابعة القراءة' : 'ابدأ القراءة');
    final startIcon = completed
        ? Icons.replay_rounded
        : (progress != null && progress.pageIndex > 0 ? Icons.auto_stories_rounded : Icons.menu_book_rounded);

    final infoItems = <_InfoItem>[
      _InfoItem(Icons.category_rounded, 'التصنيف', book.category),
      _InfoItem(Icons.menu_book_rounded, 'عدد الصفحات', '${book.pages} صفحة'),
      _InfoItem(Icons.star_rounded, 'التقييم', '${book.rating} من 5'),
      _InfoItem(Icons.groups_rounded, 'القرّاء', '${formatCount(book.readers)} قارئ'),
      _InfoItem(Icons.translate_rounded, 'اللغة', 'العربية'),
      _InfoItem(Icons.layers_rounded, 'الصيغة', book.hasAudio ? 'نص رقمي + صوتي' : 'نص رقمي'),
      if (book.hasAudio) _InfoItem(Icons.record_voice_over_rounded, 'الراوي', book.narrator),
      if (book.hasAudio) _InfoItem(Icons.headphones_rounded, 'مدة الاستماع', formatMinutes(book.audioMinutes)),
      _InfoItem(
        Icons.offline_pin_rounded,
        'التوفر',
        fullyDownloaded ? 'محمّل دون إنترنت' : 'متاح فورًا',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الكتاب'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 270,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.alphaBlend(palette.b.withValues(alpha: 0.48), scheme.surface),
                          scheme.surface.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  const SizedBox(height: 8),
                  BookCover(book, width: 164, radius: 22),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      book.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(fontSize: 25, height: 1.35),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    book.author,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: palette.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SurfaceChip(
                          icon: Icons.star_rounded,
                          label: '${book.rating} من 5',
                          color: kGold,
                        ),
                        SurfaceChip(
                          icon: Icons.menu_book_rounded,
                          label: '${book.pages} صفحة',
                        ),
                        SurfaceChip(
                          icon: categoryIcon(book.category),
                          label: book.category,
                          color: palette.accent,
                        ),
                        if (book.hasAudio)
                          SurfaceChip(
                            icon: Icons.headphones_rounded,
                            label: formatMinutes(book.audioMinutes),
                            color: scheme.secondary,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 13),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final tag in book.tags)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
                            ),
                            child: Text(
                              tag,
                              style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        if (completed)
                          _StatusBox(
                            icon: Icons.task_alt_rounded,
                            color: scheme.secondary,
                            title: 'أكملت قراءة هذا الكتاب',
                            subtitle: 'يمكنك العودة إلى أي فصل أو إعادة القراءة من البداية',
                          )
                        else if (progress != null)
                          _ProgressBox(progress: progress),
                        if (completed || progress != null) const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              state.selectionHaptic();
                              startReading(context, book, restart: completed);
                            },
                            icon: Icon(startIcon, size: 21),
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text(startLabel)),
                          ),
                        ),
                        if (book.hasAudio) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.tonalIcon(
                              onPressed: () => playBookAudio(context, book),
                              icon: const Icon(Icons.play_arrow_rounded, size: 23),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('استمع إلى الكتاب الصوتي  •  ${formatMinutes(book.audioMinutes)}'),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionTile(
                                icon: favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                label: favorite ? 'مفضّلة' : 'المفضلة',
                                active: favorite,
                                activeColor: kCoral,
                                onTap: () {
                                  final added = !favorite;
                                  state.toggleFavorite(book);
                                  showAppSnack(
                                    context,
                                    added ? 'أضيف «${book.title}» إلى المفضلة' : 'أزيل الكتاب من المفضلة',
                                    icon: added ? Icons.favorite_rounded : Icons.heart_broken_rounded,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionTile(
                                icon: downloading
                                    ? Icons.downloading_rounded
                                    : (fullyDownloaded ? Icons.offline_pin_rounded : Icons.download_rounded),
                                label: downloading ? 'جارٍ التحميل' : (fullyDownloaded ? 'محمّل' : 'تحميل'),
                                active: fullyDownloaded,
                                activeColor: scheme.secondary,
                                loading: downloading,
                                onTap: () => showDownloadSheet(context, book),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionTile(
                                icon: inAnyShelf ? Icons.bookmark_added_rounded : Icons.playlist_add_rounded,
                                label: inAnyShelf ? 'في رفّ' : 'أضف لرفّ',
                                active: inAnyShelf,
                                onTap: () => showAddToShelfSheet(context, book),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SectionHeader(title: 'نبذة عن الكتاب'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              book.description,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.9, color: scheme.onSurface.withValues(alpha: 0.9)),
            ),
          ),
          if (book.hasAudio) ...[
            const SectionHeader(
              title: 'الكتاب الصوتي',
              subtitle: 'استمع إلى العمل كاملًا أثناء الطريق أو قبل النوم',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _AudioBanner(book: book),
            ),
          ],
          SectionHeader(
            title: 'فهرس القراءة',
            subtitle: 'يمكنك البدء من أي فصل مباشرة',
          ),
          for (final entry in chapterEntries)
            _ChapterRow(
              page: entry.value,
              pageNumber: entry.key + 1,
              onTap: () {
                state.selectionHaptic();
                startReading(context, book, page: entry.key);
              },
            ),
          const SectionHeader(title: 'معلومات سريعة'),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 40 - 10) / 2;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final item in infoItems)
                      SizedBox(width: cardWidth, child: _InfoCard(item: item)),
                  ],
                ),
              );
            },
          ),
          SectionHeader(
            title: 'قد يعجبك أيضًا',
            subtitle: 'كتب من العالم نفسه وروح قريبة',
          ),
          SizedBox(
            height: relatedHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: related.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final item = related[index];
                return BookCard(
                  book: item,
                  width: 132,
                  onTap: () => openBookDetails(context, item),
                  onPlay: item.hasAudio ? () => playBookAudio(context, item) : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBox extends StatelessWidget {
  const _StatusBox({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(color: color, fontSize: 13.5)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 11.5, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBox extends StatelessWidget {
  const _ProgressBox({required this.progress});

  final ReadingProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.bookmark_rounded, color: scheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'توقفت عند الصفحة ${progress.pageIndex + 1} من ${progress.totalPages}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${progress.percent}%',
                style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ThinProgress(value: progress.fraction, height: 5),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.activeColor,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color? activeColor;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final highlight = activeColor ?? scheme.primary;
    return Material(
      color: active ? highlight.withValues(alpha: 0.09) : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 82),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? highlight.withValues(alpha: 0.45) : scheme.outlineVariant.withValues(alpha: 0.42),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.3, color: highlight),
                )
              else
                Icon(icon, size: 24, color: active ? highlight : scheme.primary),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: active ? highlight : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AudioBanner extends StatelessWidget {
  const _AudioBanner({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.secondary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => playBookAudio(context, book),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.secondary.withValues(alpha: 0.28)),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      scheme.secondary.withValues(alpha: 0.35),
                      scheme.secondary.withValues(alpha: 0.12),
                    ],
                  ),
                ),
                child: Icon(Icons.graphic_eq_rounded, color: scheme.secondary, size: 27),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'استمع إلى الكتاب كاملًا',
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${formatMinutes(book.audioMinutes)}  •  بصوت ${book.narrator}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.secondary,
                ),
                child: Icon(Icons.play_arrow_rounded, color: scheme.onSecondary, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({required this.page, required this.pageNumber, required this.onTap});

  final ReaderPage page;
  final int pageNumber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.38)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.article_outlined, size: 19, color: scheme.primary),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        page.chapterLabel,
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        page.chapterTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'صفحة $pageNumber',
                  style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoItem {
  const _InfoItem(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.item});

  final _InfoItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(item.icon, size: 15, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 11.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(fontSize: 13.5, height: 1.4),
          ),
        ],
      ),
    );
  }
}
