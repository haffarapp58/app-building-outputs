import 'package:flutter/material.dart';

import '../catalog.dart';
import '../models.dart';
import '../navigation.dart';
import '../state.dart';
import '../widgets/common.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String? _category;
  int _sort = 0;
  bool _listView = false;

  static const _sortLabels = ['الأكثر قراءة', 'الأعلى تقييمًا', 'أبجديًا', 'الأقل صفحات'];

  List<Book> get _filtered {
    final list = _category == null
        ? [...LibraryCatalog.books]
        : [...LibraryCatalog.byCategory(_category!)];
    switch (_sort) {
      case 0:
        list.sort((a, b) => b.readers.compareTo(a.readers));
        break;
      case 1:
        list.sort((a, b) {
          final rating = b.rating.compareTo(a.rating);
          if (rating != 0) return rating;
          return b.readers.compareTo(a.readers);
        });
        break;
      case 2:
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
      default:
        list.sort((a, b) => a.pages.compareTo(b.pages));
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final books = _filtered;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المكتبة'),
        actions: [
          IconButton(
            onPressed: () => openSearch(context),
            tooltip: 'البحث في المكتبة',
            icon: const Icon(Icons.search_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
            child: Material(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => openSearch(context),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, size: 21, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'ابحث بالعنوان أو المؤلف أو التصنيف',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      Icon(Icons.tune_rounded, size: 19, color: scheme.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 46 + (scale - 1) * 12,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _CategoryChip(
                  label: 'كل الكتب',
                  count: LibraryCatalog.books.length,
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final category in kCategories)
                  _CategoryChip(
                    label: category.name,
                    count: LibraryCatalog.byCategory(category.name).length,
                    selected: _category == category.name,
                    onTap: () => setState(() => _category = category.name),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${books.length} كتابًا${_category == null ? '' : ' في $_category'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                PopupMenuButton<int>(
                  tooltip: 'ترتيب الكتب',
                  initialValue: _sort,
                  onSelected: (value) => setState(() => _sort = value),
                  itemBuilder: (context) => [
                    for (var i = 0; i < _sortLabels.length; i++)
                      PopupMenuItem<int>(
                        value: i,
                        child: Row(
                          children: [
                            Icon(
                              i == _sort ? Icons.check_rounded : Icons.swap_vert_rounded,
                              size: 18,
                              color: i == _sort ? scheme.primary : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Text(_sortLabels[i]),
                          ],
                        ),
                      ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_vert_rounded, size: 17, color: scheme.primary),
                        const SizedBox(width: 5),
                        Text(
                          _sortLabels[_sort],
                          style: theme.textTheme.labelSmall?.copyWith(fontSize: 11.5, color: scheme.onSurface),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.expand_more_rounded, size: 17, color: scheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                IconButton(
                  onPressed: () {
                    state.selectionHaptic();
                    setState(() => _listView = !_listView);
                  },
                  tooltip: _listView ? 'عرض شبكي' : 'عرض قائمة',
                  icon: Icon(_listView ? Icons.grid_view_rounded : Icons.view_agenda_outlined),
                ),
              ],
            ),
          ),
          Expanded(
            child: books.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'لا كتب في هذا التصنيف',
                    message: 'اختر تصنيفًا آخر أو عد إلى كل الكتب لتستكشف المكتبة كاملة.',
                    actionLabel: 'عرض كل الكتب',
                    onAction: () => setState(() => _category = null),
                  )
                : _listView
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                        itemCount: books.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          color: scheme.outlineVariant.withValues(alpha: 0.25),
                        ),
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return BookListTile(
                            book: book,
                            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                            onTap: () => openBookDetails(context, book),
                            onPlay: book.hasAudio ? () => playBookAudio(context, book) : null,
                          );
                        },
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final columns = width >= 1020
                              ? 5
                              : width >= 800
                                  ? 4
                                  : width >= 560
                                      ? 3
                                      : 2;
                          const spacing = 14.0;
                          final cardWidth = (width - 40 - spacing * (columns - 1)) / columns;
                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                            child: Wrap(
                              spacing: spacing,
                              runSpacing: 22,
                              children: [
                                for (final book in books)
                                  SizedBox(
                                    width: cardWidth,
                                    child: BookCard(
                                      book: book,
                                      width: cardWidth,
                                      onTap: () => openBookDetails(context, book),
                                      onPlay: book.hasAudio ? () => playBookAudio(context, book) : null,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: selected ? scheme.primary.withValues(alpha: 0.18) : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? scheme.primary.withValues(alpha: 0.65) : scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected ? scheme.primary : scheme.onSurface,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '$count',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
