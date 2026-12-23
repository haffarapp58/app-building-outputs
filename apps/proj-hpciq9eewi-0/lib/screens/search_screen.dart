import 'package:flutter/material.dart';

import '../catalog.dart';
import '../models.dart';
import '../navigation.dart';
import '../podcasts.dart';
import '../state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/podcast_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchFilters {
  const _SearchFilters({this.category, this.audioOnly = false, this.downloadedOnly = false});
  final String? category;
  final bool audioOnly;
  final bool downloadedOnly;
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _category;
  bool _audioOnly = false;
  bool _downloadedOnly = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _hasFilters => _category != null || _audioOnly || _downloadedOnly;
  String get _query => _controller.text.trim();
  bool get _active => _query.isNotEmpty || _hasFilters;

  void _setQuery(String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() {});
    _focusNode.requestFocus();
  }

  void _clearFilters() {
    setState(() {
      _category = null;
      _audioOnly = false;
      _downloadedOnly = false;
    });
  }

  List<Book> _bookResults(AppState state) {
    final q = normalizeArabic(_query);
    final scored = <MapEntry<Book, int>>[];
    for (final book in LibraryCatalog.books) {
      if (_category != null && book.category != _category) continue;
      if (_audioOnly && !book.hasAudio) continue;
      if (_downloadedOnly && !state.downloadedText.contains(book.title) && !state.downloadedAudio.contains(book.title)) {
        continue;
      }
      if (q.isEmpty) {
        scored.add(MapEntry(book, 0));
        continue;
      }
      final title = normalizeArabic(book.title);
      final author = normalizeArabic(book.author);
      final category = normalizeArabic(book.category);
      final tags = normalizeArabic(book.tags.join(' '));
      final description = normalizeArabic(book.description);
      var score = 0;
      if (title.contains(q)) score += 100 + (title.startsWith(q) ? 30 : 0);
      if (author.contains(q)) score += 65 + (author == q ? 20 : 0);
      if (tags.contains(q)) score += 32;
      if (category.contains(q)) score += 28;
      if (description.contains(q)) score += 12;
      if (score > 0) scored.add(MapEntry(book, score));
    }
    scored.sort((a, b) {
      final score = b.value.compareTo(a.value);
      if (score != 0) return score;
      final rating = b.key.rating.compareTo(a.key.rating);
      if (rating != 0) return rating;
      return b.key.readers.compareTo(a.key.readers);
    });
    return scored.map((e) => e.key).toList();
  }

  List<Podcast> _podcastResults() {
    final q = normalizeArabic(_query);
    if (q.isEmpty) return const [];
    final matches = <Podcast>[];
    for (final podcast in kPodcasts) {
      final haystack = normalizeArabic([
        podcast.title,
        podcast.host,
        podcast.category,
        podcast.description,
        ...podcast.episodes.map((e) => '${e.title} ${e.description}'),
      ].join(' '));
      if (haystack.contains(q)) matches.add(podcast);
    }
    return matches;
  }

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<_SearchFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _FilterSheet(
        initial: _SearchFilters(category: _category, audioOnly: _audioOnly, downloadedOnly: _downloadedOnly),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _category = result.category;
        _audioOnly = result.audioOnly;
        _downloadedOnly = result.downloadedOnly;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = _bookResults(state);
    final podcasts = _podcastResults();
    final filterCount = (_category == null ? 0 : 1) + (_audioOnly ? 1 : 0) + (_downloadedOnly ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: false,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'ابحث عن كتاب أو مؤلف',
            filled: true,
            fillColor: scheme.surfaceContainer,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            prefixIcon: Icon(Icons.search_rounded, size: 21, color: scheme.onSurfaceVariant),
            prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _controller.clear();
                      setState(() {});
                    },
                    tooltip: 'مسح البحث',
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
            suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: scheme.primary, width: 1.4),
            ),
          ),
        ),
        actions: [
          Badge(
            isLabelVisible: filterCount > 0,
            smallSize: 8,
            backgroundColor: scheme.primary,
            child: IconButton(
              onPressed: _openFilters,
              tooltip: 'تصفية البحث',
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          if (_hasFilters)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_category != null)
                    _ActiveFilter(
                      label: _category!,
                      onRemove: () => setState(() => _category = null),
                    ),
                  if (_audioOnly)
                    _ActiveFilter(
                      label: 'كتب صوتية فقط',
                      onRemove: () => setState(() => _audioOnly = false),
                    ),
                  if (_downloadedOnly)
                    _ActiveFilter(
                      label: 'متاح دون إنترنت',
                      onRemove: () => setState(() => _downloadedOnly = false),
                    ),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('مسح الكل'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _active
                ? _buildResults(context, state, books, podcasts)
                : _buildDiscover(context, state),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, AppState state, List<Book> books, List<Podcast> podcasts) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (books.isEmpty && podcasts.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'لم نجد نتائج مطابقة',
        message: 'جرّب كلمة أقصر، أو اسم مؤلف، أو أزل بعض عوامل التصفية.',
        actionLabel: _hasFilters ? 'إزالة التصفية' : 'مسح البحث',
        onAction: () {
          if (_hasFilters) {
            _clearFilters();
          } else {
            _controller.clear();
            setState(() {});
          }
        },
      );
    }

    final total = books.length + podcasts.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Text(
          'نتائج البحث  •  $total',
          style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        for (final book in books) ...[
          BookListTile(
            book: book,
            padding: const EdgeInsets.symmetric(vertical: 8),
            onTap: () => openBookDetails(context, book),
            onPlay: book.hasAudio ? () => playBookAudio(context, book) : null,
          ),
          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.25)),
        ],
        if (podcasts.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(Icons.podcasts_rounded, size: 19, color: scheme.secondary),
              const SizedBox(width: 7),
              Text('بودكاست', style: theme.textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 12),
          for (final podcast in podcasts) ...[
            PodcastCard(
              podcast: podcast,
              width: MediaQuery.sizeOf(context).width - 40,
              onTap: () => openPodcast(context, podcast),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Widget _buildDiscover(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final authorCounts = <String, int>{};
    for (final book in LibraryCatalog.books) {
      authorCounts.update(book.author, (v) => v + 1, ifAbsent: () => 1);
    }
    final authors = authorCounts.entries.toList()
      ..sort((a, b) {
        final count = b.value.compareTo(a.value);
        if (count != 0) return count;
        return a.key.compareTo(b.key);
      });
    final picks = LibraryCatalog.featured.take(6).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text('جرّب البحث عن', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final suggestion in const ['الطيب صالح', 'نجيب محفوظ', 'فلسفة', 'روايات', 'شعر', 'بودكاست', 'علم النفس', 'رحلات'])
              ActionChip(
                avatar: const Icon(Icons.north_west_rounded, size: 15),
                label: Text(suggestion),
                onPressed: () => _setQuery(suggestion),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(child: Text('مؤلفون للاستكشاف', style: theme.textTheme.titleLarge)),
            Text('${authors.length} مؤلفًا', style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 8),
        for (final entry in authors.take(6))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _setQuery(entry.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary.withValues(alpha: 0.14),
                          border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          entry.key.substring(0, 1),
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(color: scheme.primary, fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.key, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                            Text(
                              '${entry.value} ${entry.value == 1 ? 'عمل' : 'أعمال'} في المكتبة',
                              style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.search_rounded, size: 19, color: scheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text('مختارات لك', style: theme.textTheme.titleLarge),
        const SizedBox(height: 6),
        for (final book in picks) ...[
          BookListTile(
            book: book,
            padding: const EdgeInsets.symmetric(vertical: 8),
            onTap: () => openBookDetails(context, book),
            onPlay: book.hasAudio ? () => playBookAudio(context, book) : null,
          ),
          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.25)),
        ],
      ],
    );
  }
}

class _ActiveFilter extends StatelessWidget {
  const _ActiveFilter({required this.label, required this.onRemove});
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InputChip(
      label: Text(label),
      onDeleted: onRemove,
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
      deleteIconColor: scheme.primary,
      backgroundColor: scheme.primary.withValues(alpha: 0.12),
      side: BorderSide(color: scheme.primary.withValues(alpha: 0.3)),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});
  final _SearchFilters initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  String? _category;
  bool _audioOnly = false;
  bool _downloadedOnly = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initial.category;
    _audioOnly = widget.initial.audioOnly;
    _downloadedOnly = widget.initial.downloadedOnly;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
          children: [
            Text('تصفية البحث', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'ضيّق النتائج حسب التصنيف أو التوفر دون إنترنت.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            Text('التصنيف', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('كل التصنيفات'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final category in kCategories)
                  ChoiceChip(
                    label: Text(category.name),
                    selected: _category == category.name,
                    onSelected: (_) => setState(() => _category = category.name),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Text('خيارات إضافية', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            FilterChip(
              avatar: Icon(Icons.headphones_rounded, size: 18, color: _audioOnly ? scheme.primary : scheme.onSurfaceVariant),
              label: const Text('كتب صوتية فقط'),
              selected: _audioOnly,
              onSelected: (value) => setState(() => _audioOnly = value),
            ),
            const SizedBox(height: 8),
            FilterChip(
              avatar: Icon(Icons.offline_pin_rounded, size: 18, color: _downloadedOnly ? scheme.primary : scheme.onSurfaceVariant),
              label: const Text('متاح دون إنترنت'),
              selected: _downloadedOnly,
              onSelected: (value) => setState(() => _downloadedOnly = value),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _category = null;
                        _audioOnly = false;
                        _downloadedOnly = false;
                      });
                    },
                    child: const Text('إعادة تعيين'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () {
                      AppScope.read(context).selectionHaptic();
                      Navigator.of(context).pop(
                        _SearchFilters(
                          category: _category,
                          audioOnly: _audioOnly,
                          downloadedOnly: _downloadedOnly,
                        ),
                      );
                    },
                    child: const FittedBox(fit: BoxFit.scaleDown, child: Text('عرض النتائج')),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
