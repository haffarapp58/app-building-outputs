import 'dart:ui' show Color;

enum League { saudi, premier, laliga, bundesliga, serieA, ucl }

extension LeagueX on League {
  String get label => switch (this) {
        League.saudi => 'دوري روشن',
        League.premier => 'الدوري الإنجليزي',
        League.laliga => 'الدوري الإسباني',
        League.bundesliga => 'الدوري الألماني',
        League.serieA => 'الدوري الإيطالي',
        League.ucl => 'دوري أبطال أوروبا',
      };

  String get emoji => switch (this) {
        League.saudi => '🇸🇦',
        League.premier => '🦁',
        League.laliga => '🇪🇸',
        League.bundesliga => '🇩🇪',
        League.serieA => '🇮🇹',
        League.ucl => '🏆',
      };
}

enum MatchStatus { live, upcoming, finished }

enum MatchDay { yesterday, today, tomorrow }

enum MatchFilter { all, live, upcoming, finished }

extension MatchFilterX on MatchFilter {
  String get label => switch (this) {
        MatchFilter.all => 'الكل',
        MatchFilter.live => 'مباشر',
        MatchFilter.upcoming => 'القادمة',
        MatchFilter.finished => 'المنتهية',
      };
}

enum MatchEventType { goal, yellowCard, redCard, substitution }

extension MatchEventTypeX on MatchEventType {
  String get label => switch (this) {
        MatchEventType.goal => 'هدف',
        MatchEventType.yellowCard => 'بطاقة صفراء',
        MatchEventType.redCard => 'بطاقة حمراء',
        MatchEventType.substitution => 'تبديل',
      };
}

enum NewsCategory { saudi, europe, national, transfers }

extension NewsCategoryX on NewsCategory {
  String get label => switch (this) {
        NewsCategory.saudi => 'دوري روشن',
        NewsCategory.europe => 'أوروبا',
        NewsCategory.national => 'المنتخبات',
        NewsCategory.transfers => 'انتقالات',
      };

  String get sectionTitle => switch (this) {
        NewsCategory.saudi => 'أخبار دوري روشن',
        NewsCategory.europe => 'أخبار أوروبا',
        NewsCategory.national => 'أخبار المنتخبات',
        NewsCategory.transfers => 'أخبار الانتقالات',
      };
}

class Team {
  final String name;
  final String shortName;
  final Color color;

  const Team({
    required this.name,
    required this.shortName,
    required this.color,
  });
}

class MatchEvent {
  final int minute;
  final MatchEventType type;
  final String teamName;
  final String description;

  const MatchEvent({
    required this.minute,
    required this.type,
    required this.teamName,
    required this.description,
  });
}

class MatchStats {
  final int homePossession;
  final int awayPossession;
  final int homeShots;
  final int awayShots;
  final int homeOnTarget;
  final int awayOnTarget;
  final int homeCorners;
  final int awayCorners;

  const MatchStats({
    required this.homePossession,
    required this.awayPossession,
    required this.homeShots,
    required this.awayShots,
    required this.homeOnTarget,
    required this.awayOnTarget,
    required this.homeCorners,
    required this.awayCorners,
  });
}

class Match {
  final String id;
  final League league;
  final Team homeTeam;
  final Team awayTeam;
  final int? homeScore;
  final int? awayScore;
  final MatchStatus status;
  final MatchDay day;
  final String kickoff;
  final int? minute;
  final String venue;
  final String channel;
  final List<MatchEvent> events;
  final MatchStats? stats;
  final bool featured;

  const Match({
    required this.id,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    required this.status,
    required this.day,
    required this.kickoff,
    required this.venue,
    required this.channel,
    this.homeScore,
    this.awayScore,
    this.minute,
    this.events = const [],
    this.stats,
    this.featured = false,
  });

  bool get hasStarted => status != MatchStatus.upcoming;

  String get scoreLabel =>
      hasStarted ? '${homeScore ?? 0} - ${awayScore ?? 0}' : kickoff;

  String get dayLabel => switch (day) {
        MatchDay.yesterday => 'أمس',
        MatchDay.today => 'اليوم',
        MatchDay.tomorrow => 'غدًا',
      };

  String get centerSubtitle =>
      status == MatchStatus.live ? 'الدقيقة $minute' : dayLabel;

  String get scheduleLabel => switch (status) {
        MatchStatus.live => 'انطلقت عند $kickoff، الدقيقة $minute',
        MatchStatus.finished => 'انتهت المباراة، انطلقت عند $kickoff',
        MatchStatus.upcoming => 'موعد الانطلاق: $dayLabel $kickoff',
      };
}

class NewsArticle {
  final String id;
  final String title;
  final String summary;
  final NewsCategory category;
  final String source;
  final String timeLabel;
  final int readMinutes;
  final String emoji;
  final bool featured;
  final List<String> paragraphs;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.source,
    required this.timeLabel,
    required this.readMinutes,
    required this.emoji,
    required this.paragraphs,
    this.featured = false,
  });
}
