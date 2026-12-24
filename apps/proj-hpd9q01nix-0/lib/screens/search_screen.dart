import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';
import 'book_detail_screen.dart';

enum _SearchScope { all, books, audio }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.state});

  final LibraryState state;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  _SearchScope _scope = _SearchScope.all;
  bool _browseAll = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool updateField = true}) {
    if (updateField) {
      _controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    setState(() {
      _query = value;
      _browseAll = false;
      _scope = _SearchScope.all;
    });
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _query = '';
      _browseAll = false;
    });
  }

  List<Book> _matchingBooks(String query) {
    return kBooks.where((Book book) {
      final String haystack = <String>[
        book.title,
        book.author,
        book.category.label,
        book.era,
        book.description,
        ...book.tags,
      ].join(' ');
      return arabicContains(haystack, query);
    }).toList(growable: false);
  }

  List<AudioWork> _matchingAudio(String query) {
    return kAudioWorks.where((AudioWork work) {
      final String haystack = <String>[
        work.title,
        work.creator,
        work.description,
        work.kindLabel,
        ...work.chapters.map((AudioChapter c) => c.title),
      ].join(' ');
      return arabicContains(haystack, query);
    }).toList(growable: false);
  }

  List<String> _popularAuthors() {
    final Map<String, int> counts = <String, int>{};
    for (final Book book in kBooks) {
      counts.update(book.author, (int value) => value + 1, ifAbsent: () => 1);
    }
    final List<MapEntry<String, int>> entries = counts.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) {
        final int byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return entries.take(8).map((MapEntry<String, int> e) => e.key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final String query = _query.trim();
    final bool hasQuery = query.isNotEmpty;
    final List<Book> books = !hasQuery || _scope == _SearchScope.audio
        ? const <Book>[]
        : _matchingBooks(query);
    final List<AudioWork> audio = !hasQuery || _scope == _SearchScope.books
        ? const <AudioWork>[]
        : _matchingAudio(query);
    final int total = books.length + audio.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('البحث في المكتبة'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (String value) {
                setState(() {
                  _query = value;
                  _browseAll = false;
                });
              },
              decoration: InputDecoration(
                hintText: 'ابحث عن كتاب، مؤلف، أو عمل صوتي',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: hasQuery
                    ? IconButton(
                        onPressed: _clear,
                        tooltip: 'مسح البحث',
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_SearchScope>(
                showSelectedIcon: false,
                segments: const <ButtonSegment<_SearchScope>>[
                  ButtonSegment<_SearchScope>(
                    value: _SearchScope.all,
                    label: Text('الكل'),
                  ),
                  ButtonSegment<_SearchScope>(
                    value: _SearchScope.books,
                    label: Text('الكتب'),
                  ),
                  ButtonSegment<_SearchScope>(
                    value: _SearchScope.audio,
                    label: Text('الصوتيات'),
                  ),
                ],
                selected: <_SearchScope>{_scope},
                onSelectionChanged: (Set<_SearchScope> selection) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _scope = selection.first;
                    if (_browseAll && _scope != _SearchScope.books) {
                      _browseAll = false;
                    }
                  });
                },
              ),
            ),
          ),
          Expanded(
            child: !hasQuery
                ? (_browseAll
                    ? _buildAllBooks(context)
                    : _buildSuggestions(context))
                : total == 0
                    ? _buildNoResults(context)
                    : _buildResults(context, books, audio, total),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> authors = _popularAuthors();
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 28),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(
            'ابحث بالعنوان أو اسم المؤلف أو التصنيف. يمكنك أيضًا البدء من اقتراحات جاهزة أدناه.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ),
        const SectionHeader(
          title: 'تصنيفات للاستكشاف',
          subtitle: 'اختر تصنيفًا لعرض كتبه',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final BookCategory category in kCategories)
                ActionChip(
                  avatar: Icon(category.icon, size: 18),
                  label: Text(category.label),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _applyQuery(category.label);
                  },
                ),
            ],
          ),
        ),
        const SectionHeader(
          title: 'مؤلفون بارزون',
          subtitle: 'اكتب اسم المؤلف أو اضغط للبحث عنه',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String author in authors)
                ActionChip(
                  avatar: const Icon(Icons.edit_note_rounded, size: 18),
                  label: Text(author),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _applyQuery(author);
                  },
                ),
            ],
          ),
        ),
        SectionHeader(
          title: 'أعمال مختارة',
          subtitle: 'ابدأ بها إن لم تكن تعرف ماذا تقرأ',
          actionLabel: 'كل الكتب',
          onAction: () {
            _controller.clear();
            setState(() {
              _scope = _SearchScope.books;
              _query = '';
              _browseAll = true;
            });
          },
        ),
        ..._buildBookTiles(context, kFeaturedBooks.take(3).toList()),
      ],
    );
  }

  Widget _buildAllBooks(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 28),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Text(
            'كل الكتب (${kBooks.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: _buildBookTiles(context, kBooks)),
        ),
      ],
    );
  }

  Widget _buildNoResults(BuildContext context) {
    final List<String> authors = _popularAuthors().take(5).toList();
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 28),
      children: <Widget>[
        EmptyState(
          icon: Icons.search_off_rounded,
          title: 'لم نعثر على نتائج',
          message:
              'جرّب اسم مؤلف أو جزءًا من العنوان، أو تحقق من كتابة الكلمة. يمكنك أيضًا تجربة أحد الاقتراحات.',
          actionLabel: 'مسح البحث',
          onAction: _clear,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Text(
            'اقتراحات سريعة',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String author in authors)
                ActionChip(
                  label: Text(author),
                  onPressed: () => _applyQuery(author),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults(
    BuildContext context,
    List<Book> books,
    List<AudioWork> audio,
    int total,
  ) {
    final ThemeData theme = Theme.of(context);
    final String summary = <String>[
      if (books.isNotEmpty) '${books.length} ${books.length == 1 ? 'كتاب' : 'كتب'}',
      if (audio.isNotEmpty) '${audio.length} ${audio.length == 1 ? 'عمل صوتي' : 'أعمال صوتية'}',
    ].join(' و');
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.manage_search_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'نتائج البحث عن «$_query»: $summary',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (books.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
            child: Text(
              'الكتب',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ..._buildBookTiles(context, books),
        ],
        if (audio.isNotEmpty) ...<Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(4, books.isEmpty ? 6 : 16, 4, 8),
            child: Text(
              'الصوتيات',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          for (final AudioWork work in audio)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AudioResultTile(
                work: work,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          AudioPlayerScreen(work: work, state: widget.state),
                    ),
                  );
                },
              ),
            ),
        ],
      ],
    );
  }

  List<Widget> _buildBookTiles(BuildContext context, List<Book> books) {
    return <Widget>[
      for (final Book book in books)
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
          child: BookListCard(
            book: book,
            isFavorite: widget.state.isFavorite(book.id),
            progress: widget.state.progressFor(book.id),
            isDownloaded: widget.state.isBookDownloaded(book.id),
            onToggleFavorite: () {
              HapticFeedback.selectionClick();
              setState(() {
                widget.state.toggleFavorite(book.id);
              });
            },
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      BookDetailScreen(book: book, state: widget.state),
                ),
              );
            },
          ),
        ),
    ];
  }
}

class AudioResultTile extends StatelessWidget {
  const AudioResultTile({super.key, required this.work, required this.onTap});

  final AudioWork work;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color base = work.coverColors.first;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: base.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(work.icon, color: base, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      work.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${work.creator} • ${work.kindLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${work.episodesLabel} • ${work.durationLabel} • استماع تجريبي',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.play_circle_outline_rounded, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
