import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';
import 'book_detail_screen.dart';
import 'reader_screen.dart';
import 'search_screen.dart';
import 'settings_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onExplore,
    required this.onOpenCategory,
    required this.onOpenListen,
    required this.onOpenShelves,
  });

  final LibraryState state;
  final VoidCallback onExplore;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onOpenListen;
  final VoidCallback onOpenShelves;

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            BookDetailScreen(book: book, state: state),
      ),
    );
  }

  void _openAudio(BuildContext context, AudioWork work) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            AudioPlayerScreen(work: work, state: state),
      ),
    );
  }

  void _continueReading(BuildContext context, Book book) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ReaderScreen(book: book, state: state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final Book? lastBook = state.lastReadBook;
        final ReadingProgress? lastProgress =
            lastBook == null ? null : state.progressFor(lastBook.id);
        final bool hasContinue = lastBook != null &&
            lastProgress != null &&
            !lastProgress.finished;

        final List<AudioWork> homeAudio = <AudioWork>[
          kAudiobooks[0],
          kAudiobooks[1],
          kPodcasts[0],
          kAudiobooks[2],
          kAudiobooks[4],
          kPodcasts[1],
        ];

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('مكتبة الأدب العربي'),
              actions: <Widget>[
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) =>
                            SearchScreen(state: state),
                      ),
                    );
                  },
                  tooltip: 'البحث في المكتبة',
                  icon: const Icon(Icons.search_rounded),
                ),
                IconButton(
                  onPressed: () => showSettingsSheet(context, state),
                  tooltip: 'الإعدادات والمظهر',
                  icon: const Icon(Icons.tune_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                    child: hasContinue
                        ? _ContinueCard(
                            book: lastBook,
                            progress: lastProgress,
                            onContinue: () => _continueReading(context, lastBook),
                            onOpenShelves: onOpenShelves,
                          )
                        : _StartCard(
                            onExplore: onExplore,
                            onOpenShelves: onOpenShelves,
                            completedCount: state.completedCount,
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                    child: Text(
                      'تصفح التصنيفات',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  CategoryChips(
                    selectedId: '',
                    includeAll: false,
                    onSelected: onOpenCategory,
                  ),
                  const SizedBox(height: 12),
                  SectionHeader(
                    title: 'مختارات لك',
                    subtitle: 'بدايات جميلة لهذا المساء',
                    actionLabel: 'المكتبة',
                    onAction: onExplore,
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 286,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: kFeaturedBooks.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (BuildContext context, int index) {
                    final Book book = kFeaturedBooks[index];
                    return BookHorizontalCard(
                      book: book,
                      onTap: () => _openBook(context, book),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 10)),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'استمع الآن',
                subtitle: 'كتب صوتية وبودكاست ثقافي',
                actionLabel: 'الكل',
                onAction: onOpenListen,
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 158,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: homeAudio.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final AudioWork work = homeAudio[index];
                    return SizedBox(
                      width: 260,
                      child: AudioMiniCard(
                        work: work,
                        onTap: () => _openAudio(context, work),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _QuoteCard(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 10)),
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'قراءات في جلسة واحدة',
                subtitle: 'أعمال قصيرة كاملة يمكنك إنهاؤها اليوم',
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 286,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: kShortReads.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (BuildContext context, int index) {
                    final Book book = kShortReads[index];
                    return BookHorizontalCard(
                      book: book,
                      onTap: () => _openBook(context, book),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: theme.brightness == Brightness.dark ? 0.7 : 1,
                      ),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.verified_rounded,
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'نصوص كاملة غير مختصرة',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${kBooks.length} عملًا كاملًا محفوظًا داخل التطبيق: ${kTotalTextChars.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (Match m) => ',')} حرفًا من الأدب العربي، تعمل كلها دون إنترنت.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.65,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({
    required this.onExplore,
    required this.onOpenShelves,
    required this.completedCount,
  });

  final VoidCallback onExplore;
  final VoidCallback onOpenShelves;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    const Color ink = Color(0xFF231805);
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[
                    Color(0xFFF7DC96),
                    Color(0xFFD9AC55),
                    Color(0xFFB07E2B),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -58,
            left: -36,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
          ),
          Positioned(
            bottom: -70,
            right: -30,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ink.withValues(alpha: 0.12),
                  width: 18,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        color: Color(0xFFF7DC96),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'مكتبتك الخاصة\nمن الأدب العربي',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '${kBooks.length} عملًا كاملًا، من كليلة ودمنة إلى زينب وفتح الأندلس. اقرأ أو استمع، ولن يضيع موضعك أبدًا.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: ink.withValues(alpha: 0.86),
                    height: 1.65,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _DarkTag(
                      icon: Icons.menu_book_rounded,
                      label: '${kBooks.length} كتابًا كاملًا',
                    ),
                    _DarkTag(
                      icon: Icons.headphones_rounded,
                      label: '${kAudiobooks.length} كتب صوتية',
                    ),
                    _DarkTag(
                      icon: Icons.podcasts_rounded,
                      label: '${kPodcasts.length} بودكاست',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onExplore();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: const Color(0xFFFFF3D6),
                      ),
                      icon: const Icon(Icons.explore_rounded),
                      label: const Text('استكشف المكتبة'),
                    ),
                    TextButton(
                      onPressed: onOpenShelves,
                      style: TextButton.styleFrom(foregroundColor: ink),
                      child: Text(
                        completedCount > 0
                            ? 'إنجازاتي ($completedCount)'
                            : 'رفوفي وتقدمي',
                      ),
                    ),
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

class _DarkTag extends StatelessWidget {
  const _DarkTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    const Color ink = Color(0xFF231805);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ink.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: ink),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.book,
    required this.progress,
    required this.onContinue,
    required this.onOpenShelves,
  });

  final Book book;
  final ReadingProgress progress;
  final VoidCallback onContinue;
  final VoidCallback onOpenShelves;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            book.coverColors[0].withValues(alpha: isDark ? 0.5 : 0.25),
            scheme.surfaceContainerLow,
            scheme.surfaceContainerLow,
          ],
          stops: const <double>[0.0, 0.55, 1.0],
        ),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.play_circle_fill_rounded, color: scheme.primary, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تابع القراءة',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: onOpenShelves,
                child: const Text('تقدمي'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              BookCover(book: book, width: 80, height: 116),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ProgressSummaryBar(
                      value: progress.fraction,
                      label:
                          'صفحة ${progress.pageIndex + 1} من ${progress.totalPages}',
                      trailing: '${progress.percent}%',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onContinue,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text('تابع من حيث توقفت • صفحة ${progress.pageIndex + 1}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            scheme.primaryContainer.withValues(alpha: 0.65),
            scheme.surfaceContainerLow,
          ],
        ),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.format_quote_rounded, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  kHomeQuote,
                  style: theme.textTheme.titleMedium?.copyWith(
                    height: 1.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  kHomeQuoteSource,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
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
