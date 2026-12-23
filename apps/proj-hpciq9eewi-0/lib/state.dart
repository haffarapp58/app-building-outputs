import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog.dart';
import 'models.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  int tabIndex = 0;
  int readerPaletteIndex = 0;
  double readerFontSize = 19;
  int readerFontIndex = 0;
  double readerLineHeight = 1.9;
  bool readerJustify = true;

  final List<String> favorites = [];
  final Set<String> downloadedText = {};
  final Set<String> downloadedAudio = {};
  final Set<String> downloading = {};
  final Map<String, ReadingProgress> progress = {};
  final Set<String> completed = {};
  final Set<String> bookmarks = {};
  final List<Shelf> shelves = [];
  int _shelfSeq = 1;

  AudioTrack? currentTrack;
  double _position = 0;
  bool isPlaying = false;
  double speed = 1;
  int sleepTimerMinutes = 0;
  Timer? _ticker;
  Timer? _sleepTimer;
  bool _disposed = false;

  double get positionSeconds => _position;
  double get remainingSeconds {
    final track = currentTrack;
    if (track == null) return 0;
    return (track.durationSeconds - _position).clamp(0, double.infinity).toDouble();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setTab(int index) {
    if (tabIndex == index) return;
    tabIndex = index;
    notifyListeners();
  }

  void goToTab(int index) {
    setTab(index);
    final root = navigatorKey.currentState;
    if (root != null) {
      root.popUntil((route) => route.isFirst);
    }
  }

  void selectionHaptic() {
    unawaited(HapticFeedback.selectionClick());
  }

  void impactHaptic() {
    unawaited(HapticFeedback.mediumImpact());
  }

  bool isFavorite(String title) => favorites.contains(title);

  void toggleFavorite(Book book) {
    if (favorites.contains(book.title)) {
      favorites.remove(book.title);
    } else {
      favorites.insert(0, book.title);
    }
    selectionHaptic();
    notifyListeners();
  }

  String _downloadKey(String title, bool audio) => '$title|${audio ? 'audio' : 'text'}';

  bool isDownloading(String title, {required bool audio}) =>
      downloading.contains(_downloadKey(title, audio));

  bool isDownloaded(String title, {required bool audio}) =>
      audio ? downloadedAudio.contains(title) : downloadedText.contains(title);

  bool isFullyDownloaded(Book book) =>
      downloadedText.contains(book.title) &&
      (!book.hasAudio || downloadedAudio.contains(book.title));

  Future<void> toggleDownload(Book book, {required bool audio}) async {
    final key = _downloadKey(book.title, audio);
    final set = audio ? downloadedAudio : downloadedText;
    if (set.contains(book.title)) {
      set.remove(book.title);
      notifyListeners();
      return;
    }
    if (downloading.contains(key)) return;
    downloading.add(key);
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (_disposed) return;
    downloading.remove(key);
    set.add(book.title);
    selectionHaptic();
    notifyListeners();
  }

  ReadingProgress? progressFor(Book book) => progress[book.title];

  bool isCompleted(Book book) => completed.contains(book.title);

  void updateReading(Book book, int pageIndex, int totalPages) {
    final existing = progress[book.title];
    if (existing != null) {
      existing.pageIndex = pageIndex;
      existing.totalPages = totalPages;
      existing.updatedAt = DateTime.now();
    } else {
      progress[book.title] = ReadingProgress(
        pageIndex: pageIndex,
        totalPages: totalPages,
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
  }

  void restartReading(Book book, int totalPages) {
    progress[book.title] = ReadingProgress(
      pageIndex: 0,
      totalPages: totalPages,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void completeBook(Book book, int totalPages) {
    final existing = progress[book.title];
    if (existing != null) {
      existing.pageIndex = totalPages - 1;
      existing.totalPages = totalPages;
      existing.updatedAt = DateTime.now();
    } else {
      progress[book.title] = ReadingProgress(
        pageIndex: totalPages - 1,
        totalPages: totalPages,
        updatedAt: DateTime.now(),
      );
    }
    completed.add(book.title);
    impactHaptic();
    notifyListeners();
  }

  List<Book> get inProgressBooks {
    final list = LibraryCatalog.books
        .where((b) => progress.containsKey(b.title) && !completed.contains(b.title))
        .toList();
    list.sort((a, b) => progress[b.title]!.updatedAt.compareTo(progress[a.title]!.updatedAt));
    return list;
  }

  List<Book> get completedBooks {
    final list = LibraryCatalog.books.where((b) => completed.contains(b.title)).toList();
    list.sort((a, b) => (progress[b.title]?.updatedAt ?? DateTime(2000))
        .compareTo(progress[a.title]?.updatedAt ?? DateTime(2000)));
    return list;
  }

  List<Book> get favoriteBooks =>
      favorites.map((title) => LibraryCatalog.find(title)).whereType<Book>().toList();

  List<Book> get downloadedBooks => LibraryCatalog.books
      .where((b) => downloadedText.contains(b.title) || downloadedAudio.contains(b.title))
      .toList();

  int get pagesRead {
    var total = 0;
    for (final entry in progress.entries) {
      if (completed.contains(entry.key)) {
        total += entry.value.totalPages;
      } else {
        total += entry.value.pageIndex + 1;
      }
    }
    return total;
  }

  bool isBookmarked(String title, int page) => bookmarks.contains('$title|$page');

  void toggleBookmark(String title, int page) {
    final key = '$title|$page';
    if (bookmarks.contains(key)) {
      bookmarks.remove(key);
    } else {
      bookmarks.add(key);
    }
    selectionHaptic();
    notifyListeners();
  }

  List<int> bookmarkedPages(String title) {
    final prefix = '$title|';
    final pages = <int>[];
    for (final key in bookmarks) {
      if (key.startsWith(prefix)) {
        final value = int.tryParse(key.substring(prefix.length));
        if (value != null) pages.add(value);
      }
    }
    pages.sort();
    return pages;
  }

  // Reader preferences
  void setReaderPalette(int index) {
    if (readerPaletteIndex == index) return;
    readerPaletteIndex = index;
    notifyListeners();
  }

  void setReaderFontSize(double value) {
    final clamped = value.clamp(16.0, 30.0).toDouble();
    if ((readerFontSize - clamped).abs() < 0.01) return;
    readerFontSize = clamped;
    notifyListeners();
  }

  void setReaderFontIndex(int index) {
    if (readerFontIndex == index) return;
    readerFontIndex = index;
    notifyListeners();
  }

  void setReaderLineHeight(double value) {
    final clamped = value.clamp(1.5, 2.6).toDouble();
    if ((readerLineHeight - clamped).abs() < 0.01) return;
    readerLineHeight = clamped;
    notifyListeners();
  }

  void setReaderJustify(bool value) {
    if (readerJustify == value) return;
    readerJustify = value;
    notifyListeners();
  }

  // Shelves
  Shelf createShelf(String name, int iconIndex) {
    final shelf = Shelf(
      id: 'shelf-${_shelfSeq++}',
      name: name.trim(),
      iconIndex: iconIndex,
      createdAt: DateTime.now(),
    );
    shelves.add(shelf);
    notifyListeners();
    return shelf;
  }

  Shelf? shelfById(String id) {
    for (final shelf in shelves) {
      if (shelf.id == id) return shelf;
    }
    return null;
  }

  bool isInShelf(Shelf shelf, Book book) => shelf.books.contains(book.title);

  void toggleBookInShelf(Shelf shelf, Book book) {
    if (shelf.books.contains(book.title)) {
      shelf.books.remove(book.title);
    } else {
      shelf.books.add(book.title);
    }
    selectionHaptic();
    notifyListeners();
  }

  void deleteShelf(Shelf shelf) {
    shelves.removeWhere((s) => s.id == shelf.id);
    notifyListeners();
  }

  // Audio player
  void playTrack(AudioTrack track) {
    if (currentTrack?.id == track.id) {
      if (!isPlaying) {
        if (_position >= track.durationSeconds) _position = 0;
        isPlaying = true;
        _startTicker();
      }
      notifyListeners();
      return;
    }
    _ticker?.cancel();
    currentTrack = track;
    _position = 0;
    isPlaying = true;
    _startTicker();
    notifyListeners();
  }

  void togglePlay() {
    final track = currentTrack;
    if (track == null) return;
    if (isPlaying) {
      isPlaying = false;
      _ticker?.cancel();
    } else {
      if (_position >= track.durationSeconds) _position = 0;
      isPlaying = true;
      _startTicker();
    }
    notifyListeners();
  }

  void pauseAudio() {
    if (!isPlaying) return;
    isPlaying = false;
    _ticker?.cancel();
    notifyListeners();
  }

  void seekTo(double seconds) {
    final track = currentTrack;
    if (track == null) return;
    _position = seconds.clamp(0.0, track.durationSeconds.toDouble()).toDouble();
    notifyListeners();
  }

  void skipBy(double seconds) {
    seekTo(_position + seconds);
  }

  void setSpeed(double value) {
    speed = value;
    notifyListeners();
  }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    sleepTimerMinutes = minutes;
    if (minutes > 0) {
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        sleepTimerMinutes = 0;
        if (isPlaying) {
          isPlaying = false;
          _ticker?.cancel();
        }
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void stopAudio() {
    _ticker?.cancel();
    _sleepTimer?.cancel();
    sleepTimerMinutes = 0;
    isPlaying = false;
    currentTrack = null;
    _position = 0;
    notifyListeners();
  }

  AudioChapter? currentChapter(AudioTrack track) {
    if (track.chapters.isEmpty) return null;
    for (final chapter in track.chapters.reversed) {
      if (_position >= chapter.startSeconds) return chapter;
    }
    return track.chapters.first;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final track = currentTrack;
      if (track == null) {
        _ticker?.cancel();
        return;
      }
      _position += speed;
      if (_position >= track.durationSeconds) {
        _position = track.durationSeconds.toDouble();
        isPlaying = false;
        _ticker?.cancel();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _sleepTimer?.cancel();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<AppScope>();
    assert(element != null, 'AppScope is missing above this context');
    return (element!.widget as AppScope).notifier!;
  }
}
