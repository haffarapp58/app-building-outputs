import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import 'book_detail_screen.dart';
import 'search_screen.dart';

enum _LibrarySort { suggested, alphabetical, shortest, longest }

extension on _LibrarySort {
  String get label => switch (this) {
        _LibrarySort.suggested => 'الترتيب المقترح',
        _LibrarySort.alphabetical => 'أبجديًا',
        _LibrarySort.shortest => 'الأقصر أولًا',
        _LibrarySort.longest => 'الأطول أولًا',
      };
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.state,
    required this.selectedCategoryId,
    required this.onCategoryChanged,
  });

  final LibraryState state;
  final String selectedCategoryId;
  final ValueChanged<String> onCategoryChanged;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _LibrarySort _sort = _LibrarySort.suggested;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _sort = _LibrarySort.suggested;
    });
    widget.onCategoryChanged('all');
  }

  List<Book> _filteredBooks() {
    final String query = _query.trim();
    final List<Book> books = kBooks.where((Book book) {
      final bool categoryMatches = widget.selectedCategoryId == 'all' ||
          book.categoryId == widget.selectedCategoryId;
      if (!categoryMatches) return false;
      if (query.isEmpty) return true;
      final String haystack = <String>[
        book.title,
        book.author,
        book.description,
        book.category.label,
        book.era,
        ...book.tags,
      ].join(' ');
      return arabicContains(haystack, query);
    }).toList();

    switch (_sort) {
      case _LibrarySort.suggested:
        break;
      case _LibrarySort.alphabetical:
        books.sort((Book a, Book b) => a.title.compareTo(b.title));
      case _LibrarySort.shortest:
        books.sort((Book a, Book b) => a.charCount.compareTo(b.charCount));
      case _LibrarySort.longest:
        books.sort((Book a, Book b) => b.charCount.compareTo(a.charCount));
    }
    return books;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (BuildContext context, _) {
        final List<Book> books = _filteredBooks();
        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('المكتبة'),
              actions: <Widget>[
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) =>
                            SearchScreen(state: widget.state),
                      ),
                    );
                  },
                  tooltip: 'بحث متقدم في الكتب والصوتيات',
                  icon: const Icon(Icons.manage_search_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  'تصفح المكتبة كاملة، وابحث بالعنوان أو المؤلف أو الوسم. كل النصوص كاملة وغير مختصرة.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.65,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (String value) {
                    setState(() {
                      _query = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'ابحث بالعنوان أو المؤلف أو الوسم',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                              });
                            },
                            tooltip: 'مسح البحث',
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: CategoryChips(
                selectedId: widget.selectedCategoryId,
                onSelected: widget.onCategoryChanged,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    Text(
                      '${formatBookCount(books.length)}${widget.selectedCategoryId == 'all' ? '' : ' في ${categoryById(widget.selectedCategoryId).label}'}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    PopupMenuButton<_LibrarySort>(
                      tooltip: 'ترتيب الكتب',
                      initialValue: _sort,
                      onSelected: (_LibrarySort value) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _sort = value;
                        });
                      },
                      itemBuilder: (BuildContext context) {
                        return <PopupMenuEntry<_LibrarySort>>[
                          for (final _LibrarySort option in _LibrarySort.values)
                            PopupMenuItem<_LibrarySort>(
                              value: option,
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    _sort == option
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 20,
                                    color: _sort == option
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(option.label)),
                                ],
                              ),
                            ),
                        ];
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.swap_vert_rounded, size: 18),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                _sort.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (books.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'لا توجد نتائج مطابقة',
                  message:
                      'جرّب كلمة أبسط أو اختر تصنيفًا آخر. كل الكتب موجودة هنا بنصوصها الكاملة.',
                  actionLabel: 'إعادة ضبط البحث',
                  onAction: _clearFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.separated(
                  itemCount: books.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final Book book = books[index];
                    return BookListCard(
                      book: book,
                      isFavorite: widget.state.isFavorite(book.id),
                      progress: widget.state.progressFor(book.id),
                      isDownloaded: widget.state.isBookDownloaded(book.id),
                      onToggleFavorite: () {
                        HapticFeedback.selectionClick();
                        widget.state.toggleFavorite(book.id);
                      },
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                BookDetailScreen(
                              book: book,
                              state: widget.state,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            if (books.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.verified_rounded,
                        size: 18,
                        color: theme.colorScheme.tertiary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'كل الكتب أعلاه نصوص كاملة، تُحفظ تلقائيًا في مكتبتك.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
