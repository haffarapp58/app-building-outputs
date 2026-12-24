import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/audio_tiles.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'book_detail_screen.dart';

void openSearch(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const SearchScreen()),
  );
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    _controller.text = value;
    _controller.selection =
        TextSelection.collapsed(offset: _controller.text.length);
    setState(() => _query = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trimmed = _query.trim();

    final authors = <String>[];
    for (final b in kBooks) {
      if (!authors.contains(b.author)) authors.add(b.author);
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => _query = v),
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              hintText: 'ابحث عن كتاب أو مؤلف أو تصنيف',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح',
                      onPressed: () => _setQuery(''),
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: trimmed.isEmpty
            ? ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Text(
                    'ابحث بالكتاب أو المؤلف أو التصنيف، وستجد النتائج فورًا.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(title: 'تصنيفات'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in kCategories)
                        ActionChip(
                          avatar: Icon(categoryIcon(c), size: 17),
                          label: Text(c),
                          onPressed: () => _setQuery(c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'مؤلفون بارزون'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in authors)
                        ActionChip(
                          avatar: const Icon(Icons.edit_rounded, size: 16),
                          label: Text(a),
                          onPressed: () => _setQuery(a),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'جرّب أيضًا'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final word in const [
                        'ليلة',
                        'حارة',
                        'نفس',
                        'حب',
                        'وطن',
                        'صوت',
                        'تاريخ',
                        'فلسفة',
                      ])
                        ActionChip(
                          avatar: const Icon(Icons.search_rounded, size: 16),
                          label: Text(word),
                          onPressed: () => _setQuery(word),
                        ),
                    ],
                  ),
                ],
              )
            : _buildResults(context, trimmed),
      ),
    );
  }

  Widget _buildResults(BuildContext context, String query) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final results = appState.search(query);

    if (results.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'لا نتائج لـ «$query»',
            message:
                'تأكد من كتابة الكلمة بشكل صحيح، أو جرّب اسم المؤلف أو التصنيف، أو ابحث بكلمة أقصر.',
            actionLabel: 'مسح البحث',
            onAction: () => _setQuery(''),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          'نتائج البحث عن «$query»',
          style: theme.textTheme.labelMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        if (results.books.isNotEmpty) ...[
          SectionHeader(title: 'كتب · ${results.books.length}'),
          for (final book in results.books) ...[
            _BookResultTile(book: book),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
        ],
        if (results.audiobooks.isNotEmpty) ...[
          SectionHeader(title: 'كتب صوتية · ${results.audiobooks.length}'),
          for (final a in results.audiobooks) ...[
            AudiobookTile(audiobook: a),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
        ],
        if (results.podcasts.isNotEmpty) ...[
          SectionHeader(title: 'بودكاست · ${results.podcasts.length}'),
          for (final p in results.podcasts) ...[
            PodcastTile(episode: p),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _BookResultTile extends StatelessWidget {
  const _BookResultTile({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openBookDetail(context, book),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              MiniCover(
                title: book.title,
                category: book.category,
                seedKey: book.id,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.author} · ${book.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
