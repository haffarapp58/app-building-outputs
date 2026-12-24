import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/shelf_sheets.dart';
import 'audio_player_screen.dart';
import 'reader_screen.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({
    super.key,
    required this.book,
    required this.state,
  });

  final Book book;
  final LibraryState state;

  void _openReader(BuildContext context) {
    HapticFeedback.lightImpact();
    final ReadingProgress? progress = state.progressFor(book.id);
    if (progress?.finished ?? false) {
      state.reopenBook(book.id);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ReaderScreen(book: book, state: state),
      ),
    );
  }

  void _openAudio(BuildContext context, AudioWork work) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            AudioPlayerScreen(work: work, state: state),
      ),
    );
  }

  void _openRelated(BuildContext context, Book related) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            BookDetailScreen(book: related, state: state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final bool favorite = state.isFavorite(book.id);
        final bool downloaded = state.isBookDownloaded(book.id);
        final ReadingProgress? progress = state.progressFor(book.id);
        final bool finished = progress?.finished ?? false;
        final AudioWork? audio = audioForBook(book.id);
        final String primaryLabel = finished
            ? 'أعد القراءة'
            : (progress != null ? 'تابع القراءة' : 'ابدأ القراءة');
        final IconData primaryIcon = finished
            ? Icons.replay_rounded
            : (progress != null
                ? Icons.play_arrow_rounded
                : Icons.menu_book_rounded);

        final List<Book> related = kBooks
            .where((Book item) =>
                item.id != book.id && item.categoryId == book.categoryId)
            .take(6)
            .toList(growable: false);

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar(
                pinned: true,
                backgroundColor: scheme.surface,
                surfaceTintColor: Colors.transparent,
                title: Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                actions: <Widget>[
                  IconButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      final bool added = state.toggleFavorite(book.id);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              added
                                  ? 'أُضيف الكتاب إلى المفضلة'
                                  : 'أُزيل الكتاب من المفضلة',
                            ),
                            duration: const Duration(milliseconds: 1700),
                          ),
                        );
                    },
                    tooltip: favorite
                        ? 'إزالة من المفضلة'
                        : 'إضافة إلى المفضلة',
                    icon: Icon(
                      favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: favorite ? scheme.primary : null,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _DetailHero(book: book),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _StatsCard(book: book),
                          const SizedBox(height: 18),
                          if (finished) ...<Widget>[
                            _FinishedBanner(book: book, progress: progress),
                            const SizedBox(height: 14),
                          ] else if (progress != null) ...<Widget>[
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: ProgressSummaryBar(
                                  value: progress.fraction,
                                  label:
                                      'آخر قراءة: صفحة ${progress.pageIndex + 1} من ${progress.totalPages}',
                                  trailing: '${progress.percent}%',
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _openReader(context),
                              icon: Icon(primaryIcon),
                              label: Text(primaryLabel),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              OutlinedButton.icon(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  showAddToShelfSheet(
                                    context: context,
                                    state: state,
                                    book: book,
                                  );
                                },
                                icon: const Icon(
                                  Icons.collections_bookmark_outlined,
                                  size: 20,
                                ),
                                label: const Text('أضف إلى رف'),
                              ),
                              if (audio != null)
                                OutlinedButton.icon(
                                  onPressed: () => _openAudio(context, audio),
                                  icon: const Icon(
                                    Icons.headphones_rounded,
                                    size: 20,
                                  ),
                                  label: const Text('استمع الآن'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: downloaded
                                          ? scheme.secondaryContainer
                                          : scheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      downloaded
                                          ? Icons.offline_pin_rounded
                                          : Icons.download_for_offline_outlined,
                                      color: downloaded
                                          ? scheme.onSecondaryContainer
                                          : scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'القراءة دون إنترنت',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          downloaded
                                              ? 'النسخة الكاملة محفوظة على جهازك'
                                              : 'احفظ النسخة الكاملة لقراءتها في أي وقت',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color:
                                                scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: downloaded,
                                    onChanged: (_) {
                                      HapticFeedback.selectionClick();
                                      final bool added =
                                          state.toggleBookDownload(book.id);
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              added
                                                  ? 'الكتاب جاهز للقراءة دون إنترنت'
                                                  : 'أُزيل الكتاب من التحميل',
                                            ),
                                            duration: const Duration(
                                              milliseconds: 1700,
                                            ),
                                          ),
                                        );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Text('عن الكتاب', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 10),
                          Text(
                            book.description,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.85,
                              color: scheme.onSurface.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Text('تفاصيل النسخة', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 12),
                          _DetailsCard(book: book),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                    if (related.isNotEmpty) ...<Widget>[
                      SectionHeader(
                        title: 'من التصنيف نفسه',
                        subtitle: 'كتب أخرى قد تفتح لك أبوابًا جديدة',
                      ),
                      SizedBox(
                        height: 286,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: related.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(width: 14),
                          itemBuilder: (BuildContext context, int index) {
                            final Book item = related[index];
                            return BookHorizontalCard(
                              book: item,
                              onTap: () => _openRelated(context, item),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            book.coverColors[0].withValues(alpha: isDark ? 0.55 : 0.34),
            book.coverColors[1].withValues(alpha: isDark ? 0.16 : 0.12),
            scheme.surface,
          ],
          stops: const <double>[0.0, 0.58, 1.0],
        ),
      ),
      child: Column(
        children: <Widget>[
          BookCover(book: book, width: 168, height: 246),
          const SizedBox(height: 20),
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            book.author,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              MiniTag(
                icon: book.category.icon,
                label: book.category.label,
              ),
              MiniTag(
                icon: Icons.verified_rounded,
                label: 'نص كامل غير مختصر',
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
              ),
              MiniTag(
                icon: Icons.history_edu_rounded,
                label: book.era,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final String words = book.charCount > 0
        ? '${(book.charCount / 5).round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (Match m) => ',')}'
        : '0';
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _StatBlock(
                icon: Icons.auto_stories_rounded,
                value: '${book.estimatedPages}',
                label: 'صفحة تقديرية',
              ),
            ),
            Expanded(
              child: _StatBlock(
                icon: Icons.schedule_rounded,
                value: book.readingTimeLabel,
                label: 'زمن القراءة',
              ),
            ),
            Expanded(
              child: _StatBlock(
                icon: Icons.text_snippet_outlined,
                value: words,
                label: 'كلمة تقريبًا',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishedBanner extends StatelessWidget {
  const _FinishedBanner({required this.book, required this.progress});

  final Book book;
  final ReadingProgress? progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.tertiary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.workspace_premium_rounded,
            color: scheme.onTertiaryContainer,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أتممت هذا الكتاب',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'قرأت ${formatPagesCount(progress?.totalPages ?? book.estimatedPages)} حتى النهاية. يمكنك إعادة القراءة في أي وقت.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _DetailRow(label: 'المؤلف', value: book.author),
            const Divider(height: 24),
            _DetailRow(label: 'التصنيف', value: book.category.label),
            const Divider(height: 24),
            _DetailRow(label: 'الحقبة', value: book.era),
            const Divider(height: 24),
            _DetailRow(
              label: 'حجم النص',
              value:
                  '${book.charCount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (Match m) => ',')} حرفًا',
            ),
            const Divider(height: 24),
            _DetailRow(
              label: 'النسخة',
              value: 'نص كامل وفق إصدار مؤسسة هنداوي',
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String tag in book.tags)
                  MiniTag(label: '#$tag', icon: Icons.tag_rounded),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 86,
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
