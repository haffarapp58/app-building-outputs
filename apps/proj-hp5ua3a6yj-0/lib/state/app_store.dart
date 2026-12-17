import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/dev_post.dart';

class AppStore extends ChangeNotifier {
  AppStore({bool autoLoad = true}) : _isLoading = autoLoad {
    if (autoLoad) {
      load();
    } else {
      _items.addAll(seedPosts());
    }
  }

  final List<DevPost> _items = [];

  bool _isLoading;
  Object? _loadError;
  int _loadToken = 0;
  ThemeMode _themeMode = ThemeMode.system;
  FeedFilter _feedFilter = FeedFilter.all;
  ContentKind _savedKind = ContentKind.code;

  bool get isLoading => _isLoading;
  Object? get loadError => _loadError;
  ThemeMode get themeMode => _themeMode;
  FeedFilter get feedFilter => _feedFilter;
  ContentKind get savedKind => _savedKind;

  List<DevPost> get items => List.unmodifiable(_items);

  List<DevPost> get feedItems {
    return switch (_feedFilter) {
      FeedFilter.all => List.unmodifiable(_items),
      FeedFilter.code => List.unmodifiable(
          _items.where((post) => post.kind == ContentKind.code),
        ),
      FeedFilter.post => List.unmodifiable(
          _items.where((post) => post.kind == ContentKind.post),
        ),
    };
  }

  List<DevPost> savedBy(ContentKind kind) {
    return List.unmodifiable(
      _items.where((post) => post.saved && post.kind == kind),
    );
  }

  List<DevPost> get myPosts {
    return List.unmodifiable(_items.where((post) => post.isMine));
  }

  List<DevPost> get likedPosts {
    return List.unmodifiable(_items.where((post) => post.liked));
  }

  int countOf(ContentKind kind) {
    return _items.where((post) => post.kind == kind).length;
  }

  int get savedCount => _items.where((post) => post.saved).length;

  int get likesReceived {
    return _items
        .where((post) => post.isMine)
        .fold(0, (total, post) => total + post.likes);
  }

  DevPost? postById(String id) {
    for (final post in _items) {
      if (post.id == id) return post;
    }
    return null;
  }

  Future<void> load() async {
    final token = ++_loadToken;
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (token != _loadToken) return;
      _items
        ..clear()
        ..addAll(seedPosts());
      _isLoading = false;
    } catch (error) {
      if (token != _loadToken) return;
      _isLoading = false;
      _loadError = error;
    }
    notifyListeners();
  }

  void setFeedFilter(FeedFilter filter) {
    if (_feedFilter == filter) return;
    _feedFilter = filter;
    notifyListeners();
  }

  void setSavedKind(ContentKind kind) {
    if (_savedKind == kind) return;
    _savedKind = kind;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void toggleLike(String id) {
    final post = postById(id);
    if (post == null) return;
    post.liked = !post.liked;
    post.likes += post.liked ? 1 : -1;
    if (post.likes < 0) post.likes = 0;
    notifyListeners();
  }

  void toggleSave(String id) {
    final post = postById(id);
    if (post == null) return;
    post.saved = !post.saved;
    notifyListeners();
  }

  DevPost addPost(PostDraft draft) {
    final trimmedSummary = draft.summary.trim();
    final post = DevPost(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      kind: draft.kind,
      author: currentUser,
      title: draft.title.trim(),
      summary: draft.kind == ContentKind.code
          ? (trimmedSummary.isEmpty
              ? 'مقتطف جاهز للنسخ والاستخدام.'
              : trimmedSummary)
          : '',
      content: draft.content.trim(),
      language:
          draft.kind == ContentKind.code ? (draft.language ?? 'Dart') : null,
      tags: List.unmodifiable(draft.tags),
      createdLabel: 'الآن',
      likes: 0,
      isMine: true,
    );
    _items.insert(0, post);
    notifyListeners();
    return post;
  }

  void deletePost(String id) {
    final before = _items.length;
    _items.removeWhere((post) => post.id == id && post.isMine);
    if (_items.length != before) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _loadToken++;
    super.dispose();
  }
}
