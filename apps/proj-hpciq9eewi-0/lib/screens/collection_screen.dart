import 'package:flutter/material.dart';

import '../models.dart';
import '../navigation.dart';
import '../state.dart';
import '../widgets/common.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({
    super.key,
    required this.title,
    required this.books,
    this.subtitle,
  });

  final String title;
  final List<Book> books;
  final String? subtitle;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  bool _listView = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final books = widget.books;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (books.isNotEmpty)
            IconButton(
              onPressed: () {
                state.selectionHaptic();
                setState(() => _listView = !_listView);
              },
              tooltip: _listView ? 'عرض شبكي' : 'عرض قائمة',
              icon: Icon(_listView ? Icons.grid_view_rounded : Icons.view_agenda_outlined),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: books.isEmpty
          ? EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'لا كتب في هذه المجموعة',
              message: 'ستظهر هنا الكتب التي تنتمي إلى هذه المجموعة.',
              actionLabel: 'رجوع',
              onAction: () => Navigator.of(context).maybePop(),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.subtitle != null && widget.subtitle!.trim().isNotEmpty) ...[
                        Text(
                          widget.subtitle!,
                          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.7),
                        ),
                        const SizedBox(height: 6),
                      ],
                      Text(
                        '${books.length} ${books.length == 1 ? 'كتاب' : 'كتب'} في هذه المجموعة',
                        style: theme.textTheme.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _listView ? 'اضغط على أي كتاب لفتح تفاصيله.' : 'اسحب للاستكشاف، واضغط على الغلاف لفتح الكتاب.',
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _listView
                      ? ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                          itemCount: books.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            color: scheme.outlineVariant.withValues(alpha: 0.25),
                          ),
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return BookListTile(
                              book: book,
                              padding: const EdgeInsets.symmetric(vertical: 10),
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
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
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
