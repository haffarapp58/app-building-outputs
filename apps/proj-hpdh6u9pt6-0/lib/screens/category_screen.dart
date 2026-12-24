import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'book_detail_screen.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = kBooks.where((b) => b.category == category).toList();

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child:
                        Icon(categoryIcon(category), color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$category · ${books.length} كتابًا',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'نصوص كاملة متصلة، وقراءة مريحة بلا تشتيت',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: BooksGrid(books: books)),
          ],
        ),
      ),
    );
  }
}

class BooksGrid extends StatelessWidget {
  const BooksGrid({
    super.key,
    required this.books,
    this.padding = const EdgeInsets.fromLTRB(20, 6, 20, 28),
  });

  final List<Book> books;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final innerWidth = constraints.maxWidth - padding.horizontal;
        final columns = (innerWidth / 150).floor().clamp(2, 6);
        const spacing = 14.0;
        final itemWidth = (innerWidth - spacing * (columns - 1)) / columns;
        final itemHeight = itemWidth * 1.44 + 62;

        return GridView.builder(
          padding: padding,
          itemCount: books.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 18,
            mainAxisExtent: itemHeight,
          ),
          itemBuilder: (context, i) => BookCoverTile(
            book: books[i],
            width: itemWidth,
            onTap: () => openBookDetail(context, books[i]),
          ),
        );
      },
    );
  }
}
