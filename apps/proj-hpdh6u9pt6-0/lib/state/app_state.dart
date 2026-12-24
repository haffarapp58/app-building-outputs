import 'package:flutter/foundation.dart';

import '../data/library_data.dart';
import '../models.dart';

class SearchResults {
  final List<Book> books;
  final List<Audiobook> audiobooks;
  final List<PodcastEpisode> podcasts;
  const SearchResults(this.books, this.audiobooks, this.podcasts);

  bool get isEmpty => books.isEmpty && audiobooks.isEmpty && podcasts.isEmpty;
}

String normalizeArabic(String input) {
  var s = input.trim().toLowerCase();
  const diacritics = 'ًٌٍَُِّْـ';
  for (final d in diacritics.split('')) {
    s = s.replaceAll(d, '');
  }
  s = s
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
  return s;
}

class AppState extends ChangeNotifier {
  AppState() {
    _shelves = [
      Shelf(
        id: 'shelf-classics',
        name: 'كلاسيكيات لا تُنسى',
        colorIndex: 0,
        bookIds: [
          'alf-layla',
          'kalila-wa-dimna',
          'albukhala',
          'risalat-alghufran',
          'al-ayyam',
        ],
      ),
      Shelf(
        id: 'shelf-sudan',
        name: 'أدب سوداني',
        colorIndex: 1,
        bookIds: ['mawsim-alhijra', 'urs-alzayn', 'hadath-fil-qarya'],
      ),
      Shelf(
        id: 'shelf-growth',
        name: 'عقل واقتصاد',
        colorIndex: 2,
        bookIds: [
          'quwwat-aqlik-al-batin',
          'al-adat-aldhariya',
          'limadha-tafshal-alumam',
          'fan-alhub',
        ],
      ),
    ];
  }

  late List<Shelf> _shelves;
  final Set<String> _favorites = <String>{};
  final Map<String, BookProgress> _progress = <String, BookProgress>{};
  final Set<String> _completed = <String>{};
  final Map<String, int> _audioPositions = <String, int>{};
  final Set<String> _downloads = <String>{};
  String? _lastReadId;
  int _shelfCounter = 1;

  double readerFontSize = 20;
  bool readerSerif = true;
  int readerTheme = 0; // 0 black, 1 paper, 2 slate

  List<Shelf> get shelves => List.unmodifiable(_shelves);
  Set<String> get favorites => Set.unmodifiable(_favorites);
  Set<String> get completed => Set.unmodifiable(_completed);
  Set<String> get downloads => Set.unmodifiable(_downloads);

  List<Book> get favoriteBooks =>
      kBooks.where((b) => _favorites.contains(b.id)).toList();

  List<Book> get completedBooks =>
      kBooks.where((b) => _completed.contains(b.id)).toList();

  List<Book> get inProgressBooks {
    final entries = _progress.entries
        .where((e) => !_completed.contains(e.key) && e.value.fraction > 0.004)
        .toList()
      ..sort((a, b) => b.value.updatedAt.compareTo(a.value.updatedAt));
    final result = <Book>[];
    for (final e in entries) {
      final b = bookById(e.key);
      if (b != null) result.add(b);
    }
    return result;
  }

  Book? get lastReadBook {
    if (_lastReadId != null) {
      final b = bookById(_lastReadId!);
      if (b != null) return b;
    }
    final list = inProgressBooks;
    return list.isEmpty ? null : list.first;
  }

  bool isFavorite(String id) => _favorites.contains(id);
  bool isCompleted(String id) => _completed.contains(id);
  BookProgress? progressOf(String id) => _progress[id];

  void toggleFavorite(String id) {
    if (!_favorites.add(id)) _favorites.remove(id);
    notifyListeners();
  }

  void saveProgress(String bookId, double fraction, int chapter) {
    _progress[bookId] = BookProgress(
      fraction: fraction.clamp(0.0, 1.0),
      chapter: chapter,
      updatedAt: DateTime.now(),
    );
    _lastReadId = bookId;
    notifyListeners();
  }

  void markCompleted(String bookId) {
    _completed.add(bookId);
    final prev = _progress[bookId];
    _progress[bookId] = BookProgress(
      fraction: 1,
      chapter: prev?.chapter ?? 0,
      updatedAt: DateTime.now(),
    );
    _lastReadId = bookId;
    notifyListeners();
  }

  void resetCompletion(String bookId) {
    _completed.remove(bookId);
    notifyListeners();
  }

  Shelf createShelf(String name, {int colorIndex = 0}) {
    final shelf = Shelf(
      id: 'shelf-${_shelfCounter++}-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'رف جديد' : name.trim(),
      colorIndex: colorIndex % 6,
    );
    _shelves.add(shelf);
    notifyListeners();
    return shelf;
  }

  void addToShelf(String shelfId, String bookId) {
    final shelf = _shelves.firstWhere((s) => s.id == shelfId);
    if (!shelf.bookIds.contains(bookId)) {
      shelf.bookIds.add(bookId);
      notifyListeners();
    }
  }

  void removeFromShelf(String shelfId, String bookId) {
    final shelf = _shelves.firstWhere((s) => s.id == shelfId);
    if (shelf.bookIds.remove(bookId)) notifyListeners();
  }

  void deleteShelf(String shelfId) {
    _shelves.removeWhere((s) => s.id == shelfId);
    notifyListeners();
  }

  int audioPosition(String key) => _audioPositions[key] ?? 0;

  void setAudioPosition(String key, int seconds) {
    final value = seconds < 0 ? 0 : seconds;
    if (_audioPositions[key] == value) return;
    _audioPositions[key] = value;
    notifyListeners();
  }

  bool isDownloaded(String key) => _downloads.contains(key);

  void toggleDownload(String key) {
    if (!_downloads.add(key)) _downloads.remove(key);
    notifyListeners();
  }

  void setReaderFontSize(double size) {
    readerFontSize = size.clamp(15, 30);
    notifyListeners();
  }

  void setReaderSerif(bool serif) {
    readerSerif = serif;
    notifyListeners();
  }

  void setReaderTheme(int index) {
    readerTheme = index;
    notifyListeners();
  }

  SearchResults search(String rawQuery) {
    final q = normalizeArabic(rawQuery);
    if (q.isEmpty) {
      return const SearchResults([], [], []);
    }
    bool matches(String text) => normalizeArabic(text).contains(q);

    final books = kBooks
        .where((b) =>
            matches(b.title) ||
            matches(b.author) ||
            matches(b.category) ||
            matches(b.description))
        .toList();
    final audios = kAudiobooks
        .where((a) =>
            matches(a.title) || matches(a.author) || matches(a.narrator))
        .toList();
    final pods = kPodcasts
        .where((p) =>
            matches(p.title) ||
            matches(p.show) ||
            matches(p.host) ||
            matches(p.category))
        .toList();
    return SearchResults(books, audios, pods);
  }
}

final AppState appState = AppState();
