import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/models.dart';

class LibraryState extends ChangeNotifier {
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(
    ThemeMode.dark,
  );

  final Set<String> _favorites = <String>{};
  final Set<String> _downloadedBooks = <String>{};
  final Set<String> _downloadedAudio = <String>{};
  final Map<String, ReadingProgress> _progress =
      <String, ReadingProgress>{};
  final Map<String, int> _audioChapters = <String, int>{};
  final Map<String, double> _audioSeconds = <String, double>{};

  List<Shelf> _shelves = const <Shelf>[
    Shelf(
      id: 'shelf_now',
      name: 'أقرأ الآن',
      emoji: '📖',
      bookIds: <String>['fath', 'hayy'],
    ),
    Shelf(
      id: 'shelf_next',
      name: 'قائمة الانتظار',
      emoji: '🌙',
      bookIds: <String>['kalila', 'layali', 'nabi'],
    ),
    Shelf(
      id: 'shelf_classics',
      name: 'كلاسيكيات لا تُنسى',
      emoji: '🏛️',
      bookIds: <String>['tawq', 'ghufran', 'zaynab'],
    ),
  ];

  ReaderSettings _reader = const ReaderSettings();
  int _shelfCounter = 0;

  ReaderSettings get reader => _reader;
  List<Shelf> get shelves => List<Shelf>.unmodifiable(_shelves);
  Set<String> get favorites => Set<String>.unmodifiable(_favorites);
  int get favoritesCount => _favorites.length;

  void setThemeMode(ThemeMode mode) {
    if (themeMode.value == mode) return;
    themeMode.value = mode;
    notifyListeners();
  }

  void updateReader(ReaderSettings settings) {
    if (_reader.fontSize == settings.fontSize &&
        _reader.lineHeight == settings.lineHeight &&
        _reader.font == settings.font &&
        _reader.justify == settings.justify &&
        _reader.theme == settings.theme) {
      return;
    }
    _reader = settings;
    notifyListeners();
  }

  void resetReaderSettings() {
    if (_reader.fontSize == const ReaderSettings().fontSize &&
        _reader.lineHeight == const ReaderSettings().lineHeight &&
        _reader.font == const ReaderSettings().font &&
        _reader.justify == const ReaderSettings().justify) {
      return;
    }
    _reader = _reader.copyWith(
      fontSize: const ReaderSettings().fontSize,
      lineHeight: const ReaderSettings().lineHeight,
      font: const ReaderSettings().font,
      justify: const ReaderSettings().justify,
    );
    notifyListeners();
  }

  bool isFavorite(String bookId) => _favorites.contains(bookId);

  bool toggleFavorite(String bookId) {
    final bool added;
    if (_favorites.contains(bookId)) {
      _favorites.remove(bookId);
      added = false;
    } else {
      _favorites.add(bookId);
      added = true;
    }
    notifyListeners();
    return added;
  }

  ReadingProgress? progressFor(String bookId) => _progress[bookId];

  int get completedCount =>
      _progress.values.where((ReadingProgress p) => p.finished).length;

  int get pagesRead => _progress.values.fold<int>(
        0,
        (int total, ReadingProgress p) => total + p.pageIndex + 1,
      );

  Book? get lastReadBook {
    if (_progress.isEmpty) return null;
    final List<MapEntry<String, ReadingProgress>> entries =
        _progress.entries.toList()
          ..sort(
            (MapEntry<String, ReadingProgress> a,
                    MapEntry<String, ReadingProgress> b) =>
                b.value.updatedAt.compareTo(a.value.updatedAt),
          );
    for (final MapEntry<String, ReadingProgress> entry in entries) {
      final Book? book = bookById(entry.key);
      if (book != null) return book;
    }
    return null;
  }

  List<({Book book, ReadingProgress progress})> get inProgressEntries {
    final List<({Book book, ReadingProgress progress})> entries =
        <({Book book, ReadingProgress progress})>[];
    for (final MapEntry<String, ReadingProgress> entry in _progress.entries) {
      final Book? book = bookById(entry.key);
      if (book != null && !entry.value.finished) {
        entries.add((book: book, progress: entry.value));
      }
    }
    entries.sort(
      (({Book book, ReadingProgress progress}) a,
              ({Book book, ReadingProgress progress}) b) =>
          b.progress.updatedAt.compareTo(a.progress.updatedAt),
    );
    return entries;
  }

  List<({Book book, ReadingProgress progress})> get completedEntries {
    final List<({Book book, ReadingProgress progress})> entries =
        <({Book book, ReadingProgress progress})>[];
    for (final MapEntry<String, ReadingProgress> entry in _progress.entries) {
      final Book? book = bookById(entry.key);
      if (book != null && entry.value.finished) {
        entries.add((book: book, progress: entry.value));
      }
    }
    entries.sort(
      (({Book book, ReadingProgress progress}) a,
              ({Book book, ReadingProgress progress}) b) =>
          b.progress.updatedAt.compareTo(a.progress.updatedAt),
    );
    return entries;
  }

  void saveProgress(String bookId, int pageIndex, int totalPages) {
    if (totalPages <= 0) return;
    final int safePage = pageIndex.clamp(0, totalPages - 1);
    final ReadingProgress? previous = _progress[bookId];
    _progress[bookId] = ReadingProgress(
      pageIndex: safePage,
      totalPages: totalPages,
      updatedAt: DateTime.now(),
      finished: previous?.finished ?? false,
    );
    notifyListeners();
  }

  void markFinished(String bookId, int pageIndex, int totalPages) {
    if (totalPages <= 0) return;
    final int safePage = pageIndex.clamp(0, totalPages - 1);
    _progress[bookId] = ReadingProgress(
      pageIndex: safePage,
      totalPages: totalPages,
      updatedAt: DateTime.now(),
      finished: true,
    );
    notifyListeners();
  }

  void reopenBook(String bookId) {
    final ReadingProgress? previous = _progress[bookId];
    if (previous == null || !previous.finished) return;
    _progress[bookId] = ReadingProgress(
      pageIndex: 0,
      totalPages: previous.totalPages,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void resetProgress(String bookId) {
    if (_progress.remove(bookId) != null) notifyListeners();
  }

  Shelf? shelfById(String id) {
    for (final Shelf shelf in _shelves) {
      if (shelf.id == id) return shelf;
    }
    return null;
  }

  Shelf createShelf(String name, String emoji, {String? firstBookId}) {
    final String cleanName = name.trim();
    final Shelf shelf = Shelf(
      id: 'custom_${_shelfCounter++}',
      name: cleanName.isEmpty ? 'رف بلا عنوان' : cleanName,
      emoji: emoji,
      bookIds: <String>[if (firstBookId != null) firstBookId],
      isCustom: true,
    );
    _shelves = <Shelf>[shelf, ..._shelves];
    notifyListeners();
    return shelf;
  }

  bool isBookInShelf(String shelfId, String bookId) {
    final Shelf? shelf = shelfById(shelfId);
    return shelf?.bookIds.contains(bookId) ?? false;
  }

  void addBookToShelf(String shelfId, String bookId) {
    _shelves = _shelves.map((Shelf shelf) {
      if (shelf.id != shelfId || shelf.bookIds.contains(bookId)) return shelf;
      return shelf.copyWith(bookIds: <String>[...shelf.bookIds, bookId]);
    }).toList();
    notifyListeners();
  }

  void removeBookFromShelf(String shelfId, String bookId) {
    _shelves = _shelves.map((Shelf shelf) {
      if (shelf.id != shelfId || !shelf.bookIds.contains(bookId)) return shelf;
      return shelf.copyWith(
        bookIds: shelf.bookIds
            .where((String id) => id != bookId)
            .toList(growable: false),
      );
    }).toList();
    notifyListeners();
  }

  void toggleBookInShelf(String shelfId, String bookId) {
    if (isBookInShelf(shelfId, bookId)) {
      removeBookFromShelf(shelfId, bookId);
    } else {
      addBookToShelf(shelfId, bookId);
    }
  }

  void deleteShelf(String shelfId) {
    _shelves = _shelves
        .where((Shelf shelf) => shelf.id != shelfId || !shelf.isCustom)
        .toList();
    notifyListeners();
  }

  bool isBookDownloaded(String bookId) => _downloadedBooks.contains(bookId);

  bool toggleBookDownload(String bookId) {
    final bool added;
    if (_downloadedBooks.contains(bookId)) {
      _downloadedBooks.remove(bookId);
      added = false;
    } else {
      _downloadedBooks.add(bookId);
      added = true;
    }
    notifyListeners();
    return added;
  }

  bool isAudioDownloaded(String workId) => _downloadedAudio.contains(workId);

  bool toggleAudioDownload(String workId) {
    final bool added;
    if (_downloadedAudio.contains(workId)) {
      _downloadedAudio.remove(workId);
      added = false;
    } else {
      _downloadedAudio.add(workId);
      added = true;
    }
    notifyListeners();
    return added;
  }

  AudioPosition audioPositionFor(String workId) {
    return AudioPosition(
      chapterIndex: _audioChapters[workId] ?? 0,
      seconds: _audioSeconds[workId] ?? 0,
    );
  }

  void saveAudioPosition(
    String workId,
    int chapterIndex,
    double seconds, {
    bool notify = false,
  }) {
    _audioChapters[workId] = chapterIndex;
    _audioSeconds[workId] = seconds;
    if (notify) notifyListeners();
  }

  void resetAudioPosition(String workId) {
    _audioChapters.remove(workId);
    _audioSeconds.remove(workId);
    notifyListeners();
  }

  List<AudioWork> get downloadedAudioWorks => kAudioWorks
      .where((AudioWork work) => _downloadedAudio.contains(work.id))
      .toList(growable: false);

  @override
  void dispose() {
    themeMode.dispose();
    super.dispose();
  }
}

extension LibraryAudioLookup on LibraryState {
  AudioWork? get lastAudioWork {
    for (final AudioWork work in kAudioWorks) {
      final AudioPosition position = audioPositionFor(work.id);
      if (position.chapterIndex > 0 || position.seconds > 0) return work;
    }
    return null;
  }
}
