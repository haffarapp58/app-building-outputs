import 'dart:async';

import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/lens_models.dart';

class LensScope extends InheritedNotifier<LensState> {
  const LensScope({
    super.key,
    required LensState state,
    required super.child,
  }) : super(notifier: state);

  static LensState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LensScope>();
    assert(scope != null, 'LensScope is missing above this context.');
    return scope!.notifier!;
  }

  static LensState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<LensScope>();
    assert(scope != null, 'LensScope is missing above this context.');
    return scope!.notifier!;
  }
}

class LensState extends ChangeNotifier {
  LensState()
      : posts = seedPosts(),
        reels = seedReels(),
        creators = List<Creator>.from(seedCreators) {
    _liked.add('p2');
    _followed.addAll(<String>['noor', 'sara']);
  }

  final List<Post> posts;
  final List<Reel> reels;
  final List<Creator> creators;
  final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  final Set<String> _liked = <String>{};
  final Set<String> _saved = <String>{};
  final Set<String> _followed = <String>{};
  final Set<String> _seenStories = <String>{};

  bool _isBooting = true;
  int _tabIndex = 0;
  String _searchQuery = '';
  String _activeCategory = 'الكل';
  int _nextPostId = 1;
  int _nextCommentId = 1;
  Timer? _bootTimer;

  bool get isBooting => _isBooting;
  int get tabIndex => _tabIndex;
  String get searchQuery => _searchQuery;
  String get activeCategory => _activeCategory;
  String get currentUserIdValue => currentUserId;

  Creator get currentUser =>
      creators.firstWhere((Creator creator) => creator.id == currentUserId);

  Creator creatorById(String id) {
    return creators.firstWhere(
      (Creator creator) => creator.id == id,
      orElse: () => creators.first,
    );
  }

  Post? postById(String id) {
    for (final Post post in posts) {
      if (post.id == id) {
        return post;
      }
    }
    return null;
  }

  Reel? reelById(String id) {
    for (final Reel reel in reels) {
      if (reel.id == id) {
        return reel;
      }
    }
    return null;
  }

  List<Comment> commentsFor(String momentId) {
    final Post? post = postById(momentId);
    if (post != null) {
      return post.comments;
    }
    return reelById(momentId)?.comments ?? const <Comment>[];
  }

  List<Post> get explorePosts {
    final String query = _searchQuery.trim().toLowerCase();
    return posts.where((Post post) {
      final Creator creator = creatorById(post.creatorId);
      final bool categoryMatch =
          _activeCategory == 'الكل' || post.category == _activeCategory;
      final String haystack =
          '${post.title} ${post.caption} ${post.tags.join(' ')} ${post.category} ${post.location} ${creator.name} ${creator.handle}'
              .toLowerCase();
      final bool searchMatch = query.isEmpty || haystack.contains(query);
      return categoryMatch && searchMatch;
    }).toList();
  }

  List<Post> get savedPosts =>
      posts.where((Post post) => _saved.contains(post.id)).toList();

  List<Post> get myPosts =>
      posts.where((Post post) => post.creatorId == currentUserId).toList();

  bool isLiked(String momentId) => _liked.contains(momentId);

  bool isSaved(String momentId) => _saved.contains(momentId);

  bool isFollowing(String creatorId) => _followed.contains(creatorId);

  bool isStorySeen(String creatorId) => _seenStories.contains(creatorId);

  void start() {
    _bootTimer ??= Timer(const Duration(milliseconds: 620), () {
      _isBooting = false;
      notifyListeners();
    });
  }

  void setTab(int index) {
    if (_tabIndex == index) {
      return;
    }
    _tabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    if (_activeCategory == category) {
      return;
    }
    _activeCategory = category;
    notifyListeners();
  }

  void clearExploreFilters() {
    _searchQuery = '';
    _activeCategory = 'الكل';
    notifyListeners();
  }

  void toggleLike(String momentId) {
    if (_liked.contains(momentId)) {
      _liked.remove(momentId);
      _adjustLikes(momentId, -1);
    } else {
      _liked.add(momentId);
      _adjustLikes(momentId, 1);
    }
    notifyListeners();
  }

  void _adjustLikes(String momentId, int delta) {
    final Post? post = postById(momentId);
    if (post != null) {
      post.likes = (post.likes + delta).clamp(0, 9999999);
      return;
    }
    final Reel? reel = reelById(momentId);
    if (reel != null) {
      reel.likes = (reel.likes + delta).clamp(0, 9999999);
    }
  }

  void toggleSave(String momentId) {
    if (_saved.contains(momentId)) {
      _saved.remove(momentId);
    } else {
      _saved.add(momentId);
    }
    notifyListeners();
  }

  void toggleFollow(String creatorId) {
    if (creatorId == currentUserId) {
      return;
    }
    if (_followed.contains(creatorId)) {
      _followed.remove(creatorId);
    } else {
      _followed.add(creatorId);
    }
    notifyListeners();
  }

  void markStorySeen(String creatorId) {
    if (_seenStories.add(creatorId)) {
      notifyListeners();
    }
  }

  void addComment(String momentId, String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final List<Comment> target = commentsFor(momentId).toList();
    target.add(
      Comment(
        id: 'new-comment-${_nextCommentId++}',
        authorId: currentUserId,
        text: trimmed,
        timeLabel: 'الآن',
      ),
    );
    final Post? post = postById(momentId);
    if (post != null) {
      post.comments
        ..clear()
        ..addAll(target);
    } else {
      final Reel? reel = reelById(momentId);
      if (reel != null) {
        reel.comments
          ..clear()
          ..addAll(target);
      }
    }
    notifyListeners();
  }

  void publishPost({
    required String title,
    required String caption,
    required PhotoScene scene,
    required String category,
    required List<String> tags,
  }) {
    posts.insert(
      0,
      Post(
        id: 'new-post-${_nextPostId++}',
        creatorId: currentUserId,
        title: title.trim(),
        caption: caption.trim(),
        tags: tags,
        category: category,
        scene: scene,
        location: 'من عدستك',
        timeLabel: 'الآن',
        likes: 0,
      ),
    );
    _tabIndex = 0;
    notifyListeners();
  }

  void updateProfile({required String name, required String bio}) {
    final Creator user = currentUser;
    user.name = name.trim().isEmpty ? user.name : name.trim();
    user.bio = bio.trim().isEmpty ? user.bio : bio.trim();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
  }

  Future<void> refreshFeed() async {
    await Future<void>.delayed(const Duration(milliseconds: 520));
    notifyListeners();
  }

  @override
  void dispose() {
    _bootTimer?.cancel();
    themeMode.dispose();
    super.dispose();
  }
}
