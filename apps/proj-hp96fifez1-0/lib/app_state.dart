import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  static const String featuredMatchId = 'saudi-hilal-nassr';

  final List<Match> _matches = demoMatches;
  final List<NewsArticle> _articles = demoArticles;
  final Set<String> _favoriteMatchIds = <String>{};
  final Set<String> _savedArticleIds = <String>{};

  MatchFilter _matchFilter = MatchFilter.all;
  League? _leagueFilter;
  NewsCategory? _newsCategory;
  String _lastUpdatedLabel = 'قبل دقيقتين';

  MatchFilter get matchFilter => _matchFilter;

  League? get leagueFilter => _leagueFilter;

  NewsCategory? get newsCategory => _newsCategory;

  String get lastUpdatedLabel => _lastUpdatedLabel;

  Match get featuredMatch =>
      _matches.firstWhere((match) => match.id == featuredMatchId);

  bool get showFeaturedMatch {
    if (_leagueFilter != null && _leagueFilter != featuredMatch.league) {
      return false;
    }
    return _matchFilter == MatchFilter.all || _matchFilter == MatchFilter.live;
  }

  List<Match> get visibleMatches {
    final league = _leagueFilter;
    return _matches.where((match) {
      if (league != null && match.league != league) {
        return false;
      }
      return switch (_matchFilter) {
        MatchFilter.all => true,
        MatchFilter.live => match.status == MatchStatus.live,
        MatchFilter.upcoming => match.status == MatchStatus.upcoming,
        MatchFilter.finished => match.status == MatchStatus.finished,
      };
    }).toList(growable: false);
  }

  NewsArticle get featuredArticle =>
      _articles.firstWhere((article) => article.featured);

  bool get showFeaturedArticle {
    return _newsCategory == null || _newsCategory == featuredArticle.category;
  }

  List<NewsArticle> get visibleArticles {
    final category = _newsCategory;
    return _articles
        .where((article) => category == null || article.category == category)
        .toList(growable: false);
  }

  List<Match> get favoriteMatches {
    return _matches
        .where((match) => _favoriteMatchIds.contains(match.id))
        .toList(growable: false);
  }

  List<NewsArticle> get savedArticles {
    return _articles
        .where((article) => _savedArticleIds.contains(article.id))
        .toList(growable: false);
  }

  int get favoriteCount => _favoriteMatchIds.length;

  int get savedArticleCount => _savedArticleIds.length;

  int get savedTotal => favoriteCount + savedArticleCount;

  bool isFavorite(String matchId) => _favoriteMatchIds.contains(matchId);

  bool isArticleSaved(String articleId) => _savedArticleIds.contains(articleId);

  void setMatchFilter(MatchFilter filter) {
    if (_matchFilter == filter) {
      return;
    }
    _matchFilter = filter;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void setLeagueFilter(League? league) {
    if (_leagueFilter == league) {
      return;
    }
    _leagueFilter = league;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void clearMatchFilters() {
    if (_matchFilter == MatchFilter.all && _leagueFilter == null) {
      return;
    }
    _matchFilter = MatchFilter.all;
    _leagueFilter = null;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void setNewsCategory(NewsCategory? category) {
    if (_newsCategory == category) {
      return;
    }
    _newsCategory = category;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void markRefreshed() {
    _lastUpdatedLabel = 'الآن';
    notifyListeners();
  }

  void toggleFavorite(String matchId) {
    if (!_favoriteMatchIds.add(matchId)) {
      _favoriteMatchIds.remove(matchId);
    }
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void toggleSavedArticle(String articleId) {
    if (!_savedArticleIds.add(articleId)) {
      _savedArticleIds.remove(articleId);
    }
    HapticFeedback.selectionClick();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context, {bool listen = true}) {
    final AppScope? scope = listen
        ? context.dependOnInheritedWidgetOfExactType<AppScope>()
        : context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context.');
    return scope!.notifier!;
  }
}
