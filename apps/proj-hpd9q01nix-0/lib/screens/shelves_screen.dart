import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import '../widgets/shelf_sheets.dart';
import 'book_detail_screen.dart';
import 'reader_screen.dart';
import 'shelf_detail_screen.dart';

enum _MySection { shelves, favorites, progress }

String _shelvesCountLabel(int count) {
  if (count == 1) return 'رف واحد';
  if (count == 2) return 'رفّان';
  if (count <= 10) return '$count أرفف';
  return '$count رفًا';
}

class ShelvesScreen extends StatefulWidget {
  const ShelvesScreen({
    super.key,
    required this.state,
    required this.onExplore,
  });

  final LibraryState state;
  final VoidCallback onExplore;

  @override
  State<ShelvesScreen> createState() => _ShelvesScreenState();
}

class _ShelvesScreenState extends State<ShelvesScreen> {
  _MySection _section = _MySection.shelves;

  Future<void> _createShelf() async {
    final Shelf? shelf = await showCreateShelfSheet(
      context: context,
      state: widget.state,
    );
    if (shelf != null && mounted) {
      HapticFeedback.lightImpact();
      showAppSnack(
        context,
        'أُنشئ رف «${shelf.name}» بنجاح',
        icon: Icons.collections_bookmark_rounded,
      );
    }
  }

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            BookDetailScreen(book: book, state: widget.state),
      ),
    );
  }

  void _openShelf(BuildContext context, Shelf shelf) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ShelfDetailScreen(shelfId: shelf.id, state: widget.state),
      ),
    );
  }

  void _continueReading(BuildContext context, Book book) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ReaderScreen(book: book, state: widget.state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (BuildContext context, _) {
        final List<Book> favoriteBooks = kBooks
            .where((Book book) => widget.state.isFavorite(book.id))
            .toList(growable: false);
        final List<({Book book, ReadingProgress progress})> inProgress =
            widget.state.inProgressEntries;
        final List<({Book book, ReadingProgress progress})> completed =
            widget.state.completedEntries;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(
              title: Text('رفوفي'),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_MySection>(
                    showSelectedIcon: false,
                    segments: const <ButtonSegment<_MySection>>[
                      ButtonSegment<_MySection>(
                        value: _MySection.shelves,
                        label: Text('الأرفف'),
                        icon: Icon(Icons.collections_bookmark_rounded),
                      ),
                      ButtonSegment<_MySection>(
                        value: _MySection.favorites,
                        label: Text('المفضلة'),
                        icon: Icon(Icons.favorite_rounded),
                      ),
                      ButtonSegment<_MySection>(
                        value: _MySection.progress,
                        label: Text('التقدم'),
                        icon: Icon(Icons.insights_rounded),
                      ),
                    ],
                    selected: <_MySection>{_section},
                    onSelectionChanged: (Set<_MySection> selection) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _section = selection.first;
                      });
                    },
                  ),
                ),
              ),
            ),
            ...switch (_section) {
              _MySection.shelves => _buildShelves(context),
              _MySection.favorites => _buildFavorites(context, favoriteBooks),
              _MySection.progress => _buildProgress(
                  context,
                  inProgress,
                  completed,
                ),
            },
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        );
      },
    );
  }

  List<Widget> _buildShelves(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return <Widget>[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _shelvesCountLabel(widget.state.shelves.length),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _createShelf,
                icon: const Icon(Icons.add_rounded),
                label: const Text('رف جديد'),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: widget.state.shelves.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: 10),
          itemBuilder: (BuildContext context, int index) {
            final Shelf shelf = widget.state.shelves[index];
            final List<Book> books = <Book>[
              for (final String id in shelf.bookIds)
                if (bookById(id) != null) bookById(id)!,
            ];
            return _ShelfCard(
              shelf: shelf,
              books: books,
              onTap: () => _openShelf(context, shelf),
            );
          },
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'يمكنك إضافة أي كتاب إلى أكثر من رف، وإنشاء رفوف خاصة بأسماء ورموز تحبها.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildFavorites(BuildContext context, List<Book> books) {
    if (books.isEmpty) {
      return <Widget>[
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'مفضلتك فارغة',
            message:
                'اضغط على القلب بجانب أي كتاب ليظهر هنا، وتبقى كتبك المفضلة في متناول يدك دائمًا.',
            actionLabel: 'استكشف المكتبة',
            onAction: widget.onExplore,
          ),
        ),
      ];
    }
    return <Widget>[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Text(
            '${formatBookCount(books.length)} في المفضلة',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: books.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: 10),
          itemBuilder: (BuildContext context, int index) {
            final Book book = books[index];
            return BookListCard(
              book: book,
              isFavorite: true,
              progress: widget.state.progressFor(book.id),
              isDownloaded: widget.state.isBookDownloaded(book.id),
              onToggleFavorite: () {
                HapticFeedback.selectionClick();
                widget.state.toggleFavorite(book.id);
                showAppSnack(
                  context,
                  'أُزيل «${book.title}» من المفضلة',
                  icon: Icons.heart_broken_outlined,
                );
              },
              onTap: () => _openBook(context, book),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _buildProgress(
    BuildContext context,
    List<({Book book, ReadingProgress progress})> inProgress,
    List<({Book book, ReadingProgress progress})> completed,
  ) {
    if (inProgress.isEmpty && completed.isEmpty) {
      return <Widget>[
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.insights_rounded,
            title: 'لم تبدأ رحلتك بعد',
            message:
                'افتح أي كتاب وابدأ القراءة، وسنحفظ لك الصفحة التي توقفت عندها لتكملها في أي وقت.',
            actionLabel: 'ابدأ القراءة الآن',
            onAction: widget.onExplore,
          ),
        ),
      ];
    }

    final ThemeData theme = Theme.of(context);
    return <Widget>[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: _ProgressStat(
                      icon: Icons.workspace_premium_rounded,
                      value: '${completed.length}',
                      label: 'كتب مكتملة',
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                  Expanded(
                    child: _ProgressStat(
                      icon: Icons.menu_book_rounded,
                      value: '${inProgress.length}',
                      label: 'قيد القراءة',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Expanded(
                    child: _ProgressStat(
                      icon: Icons.auto_stories_rounded,
                      value: '${widget.state.pagesRead}',
                      label: 'صفحة مقروءة',
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (inProgress.isNotEmpty) ...<Widget>[
        const SliverToBoxAdapter(
          child: SectionHeader(
            title: 'قيد القراءة',
            subtitle: 'اضغط على أي كتاب لتكمل من حيث توقفت',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: inProgress.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              final ({Book book, ReadingProgress progress}) entry =
                  inProgress[index];
              return BookListCard(
                book: entry.book,
                isFavorite: widget.state.isFavorite(entry.book.id),
                progress: entry.progress,
                isDownloaded: widget.state.isBookDownloaded(entry.book.id),
                onToggleFavorite: () {
                  HapticFeedback.selectionClick();
                  widget.state.toggleFavorite(entry.book.id);
                },
                onTap: () => _continueReading(context, entry.book),
              );
            },
          ),
        ),
      ],
      if (completed.isNotEmpty) ...<Widget>[
        const SliverToBoxAdapter(
          child: SectionHeader(
            title: 'كتب أتممتها',
            subtitle: 'إنجازاتك القرائية حتى الآن',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: completed.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              final ({Book book, ReadingProgress progress}) entry =
                  completed[index];
              return BookListCard(
                book: entry.book,
                isFavorite: widget.state.isFavorite(entry.book.id),
                progress: entry.progress,
                isDownloaded: widget.state.isBookDownloaded(entry.book.id),
                onToggleFavorite: () {
                  HapticFeedback.selectionClick();
                  widget.state.toggleFavorite(entry.book.id);
                },
                onTap: () => _openBook(context, entry.book),
              );
            },
          ),
        ),
      ],
    ];
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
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

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({
    required this.shelf,
    required this.books,
    required this.onTap,
  });

  final Shelf shelf;
  final List<Book> books;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  shelf.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      shelf.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: <Widget>[
                        MiniTag(
                          icon: Icons.menu_book_rounded,
                          label: formatBookCount(shelf.count),
                        ),
                        if (shelf.isCustom)
                          MiniTag(
                            icon: Icons.person_outline_rounded,
                            label: 'رف خاص',
                            background: scheme.secondaryContainer,
                            foreground: scheme.onSecondaryContainer,
                          ),
                      ],
                    ),
                    if (books.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        books.take(2).map((Book b) => b.title).join('، '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MiniCoverStack(books: books, height: 62),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_left_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
