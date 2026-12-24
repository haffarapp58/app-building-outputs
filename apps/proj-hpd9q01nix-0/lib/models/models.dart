import 'package:flutter/material.dart';

class BookCategory {
  const BookCategory({
    required this.id,
    required this.label,
    required this.blurb,
    required this.icon,
  });

  final String id;
  final String label;
  final String blurb;
  final IconData icon;
}

const BookCategory kAllCategory = BookCategory(
  id: 'all',
  label: 'الكل',
  blurb: 'كل الكتب',
  icon: Icons.apps_rounded,
);

const List<BookCategory> kCategories = <BookCategory>[
  BookCategory(
    id: 'historical',
    label: 'روايات تاريخية',
    blurb: 'أحداث وتاريخ',
    icon: Icons.castle_rounded,
  ),
  BookCategory(
    id: 'novel',
    label: 'روايات',
    blurb: 'حب وحياة',
    icon: Icons.menu_book_rounded,
  ),
  BookCategory(
    id: 'adab',
    label: 'أدب',
    blurb: 'نثر وحكمة',
    icon: Icons.auto_stories_rounded,
  ),
  BookCategory(
    id: 'philosophy',
    label: 'فلسفة',
    blurb: 'أسئلة كبرى',
    icon: Icons.self_improvement_rounded,
  ),
  BookCategory(
    id: 'stories',
    label: 'قصص',
    blurb: 'حكايات قصيرة',
    icon: Icons.format_quote_rounded,
  ),
  BookCategory(
    id: 'psychology',
    label: 'علم نفس',
    blurb: 'العقل والنفس',
    icon: Icons.psychology_rounded,
  ),
  BookCategory(
    id: 'economics',
    label: 'اقتصاد',
    blurb: 'ثروة ومجتمع',
    icon: Icons.insights_rounded,
  ),
];

BookCategory categoryById(String id) {
  if (id == kAllCategory.id) return kAllCategory;
  for (final category in kCategories) {
    if (category.id == id) return category;
  }
  return kAllCategory;
}

enum ReaderFont { system, naskh }

extension ReaderFontX on ReaderFont {
  String get label => switch (this) {
        ReaderFont.system => 'خط النظام',
        ReaderFont.naskh => 'خط نسخي',
      };

  String? get family => switch (this) {
        ReaderFont.system => null,
        ReaderFont.naskh => 'serif',
      };
}

enum ReaderTheme { night, sepia }

extension ReaderThemeX on ReaderTheme {
  String get label => switch (this) {
        ReaderTheme.night => 'ليلي',
        ReaderTheme.sepia => 'ورقي',
      };

  Color get background => switch (this) {
        ReaderTheme.night => const Color(0xFF050505),
        ReaderTheme.sepia => const Color(0xFFF5EDDC),
      };

  Color get textColor => switch (this) {
        ReaderTheme.night => const Color(0xFFF1E9DA),
        ReaderTheme.sepia => const Color(0xFF2B241B),
      };

  Color get mutedColor => switch (this) {
        ReaderTheme.night => const Color(0xFFA79F91),
        ReaderTheme.sepia => const Color(0xFF776A58),
      };

  Color get accentColor => switch (this) {
        ReaderTheme.night => const Color(0xFFE6C27A),
        ReaderTheme.sepia => const Color(0xFF8A5A14),
      };

  Color get surfaceColor => switch (this) {
        ReaderTheme.night => const Color(0xFF141414),
        ReaderTheme.sepia => const Color(0xFFFFF9EC),
      };

  Color get trackColor => switch (this) {
        ReaderTheme.night => const Color(0xFF2B2926),
        ReaderTheme.sepia => const Color(0xFFDED3BE),
      };
}

class ReaderSettings {
  const ReaderSettings({
    this.fontSize = 19,
    this.lineHeight = 1.9,
    this.font = ReaderFont.system,
    this.justify = true,
    this.theme = ReaderTheme.night,
  });

  final double fontSize;
  final double lineHeight;
  final ReaderFont font;
  final bool justify;
  final ReaderTheme theme;

  ReaderSettings copyWith({
    double? fontSize,
    double? lineHeight,
    ReaderFont? font,
    bool? justify,
    ReaderTheme? theme,
  }) {
    return ReaderSettings(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      font: font ?? this.font,
      justify: justify ?? this.justify,
      theme: theme ?? this.theme,
    );
  }
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryId,
    required this.description,
    required this.era,
    required this.coverColors,
    required this.icon,
    required this.tags,
    required this.fullText,
    this.hasAudio = false,
  });

  final String id;
  final String title;
  final String author;
  final String categoryId;
  final String description;
  final String era;
  final List<Color> coverColors;
  final IconData icon;
  final List<String> tags;
  final String fullText;
  final bool hasAudio;

  BookCategory get category => categoryById(categoryId);
  int get charCount => fullText.length;
  int get estimatedPages => (charCount / 950).ceil();
  int get readingMinutes => (charCount / 850).ceil().clamp(1, 100000);

  String get readingTimeLabel {
    final minutes = readingMinutes;
    if (minutes < 60) return '$minutes دقيقة';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (rest == 0) return '$hours ساعة';
    return '$hours ساعة و$rest دقيقة';
  }
}

enum AudioKind { audiobook, podcast }

class AudioChapter {
  const AudioChapter({
    required this.title,
    required this.seconds,
    this.summary,
  });

  final String title;
  final int seconds;
  final String? summary;
}

class AudioWork {
  const AudioWork({
    required this.id,
    required this.kind,
    required this.title,
    required this.creator,
    required this.description,
    required this.icon,
    required this.coverColors,
    required this.chapters,
    this.bookId,
  });

  final String id;
  final AudioKind kind;
  final String title;
  final String creator;
  final String description;
  final IconData icon;
  final List<Color> coverColors;
  final List<AudioChapter> chapters;
  final String? bookId;

  bool get isPodcast => kind == AudioKind.podcast;
  String get kindLabel => isPodcast ? 'بودكاست' : 'كتاب صوتي';
  String get unitLabel => isPodcast ? 'حلقة' : 'فصل';
  int get totalSeconds =>
      chapters.fold<int>(0, (total, chapter) => total + chapter.seconds);

  String get durationLabel => formatDurationArabic(totalSeconds);

  String get episodesLabel {
    final count = chapters.length;
    if (isPodcast) {
      if (count == 1) return 'حلقة واحدة';
      if (count == 2) return 'حلقتان';
      if (count <= 10) return '$count حلقات';
      return '$count حلقة';
    }
    if (count == 1) return 'فصل واحد';
    if (count == 2) return 'فصلان';
    if (count <= 10) return '$count فصول';
    return '$count فصلًا';
  }
}

class ReadingProgress {
  const ReadingProgress({
    required this.pageIndex,
    required this.totalPages,
    required this.updatedAt,
    this.finished = false,
  });

  final int pageIndex;
  final int totalPages;
  final DateTime updatedAt;
  final bool finished;

  double get fraction {
    if (totalPages <= 0) return 0;
    return ((pageIndex + 1) / totalPages).clamp(0.0, 1.0);
  }

  int get percent => (fraction * 100).round();
}

class Shelf {
  const Shelf({
    required this.id,
    required this.name,
    required this.emoji,
    required this.bookIds,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String emoji;
  final List<String> bookIds;
  final bool isCustom;

  int get count => bookIds.length;

  Shelf copyWith({String? name, String? emoji, List<String>? bookIds}) {
    return Shelf(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      bookIds: bookIds ?? this.bookIds,
      isCustom: isCustom,
    );
  }
}

class AudioPosition {
  const AudioPosition({this.chapterIndex = 0, this.seconds = 0});

  final int chapterIndex;
  final double seconds;
}

String formatDurationArabic(int totalSeconds) {
  final minutes = (totalSeconds / 60).round();
  if (minutes < 60) return '$minutes دقيقة';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (rest == 0) return '$hours ساعة';
  if (hours == 1) return 'ساعة و$rest دقيقة';
  if (hours == 2) return 'ساعتان و$rest دقيقة';
  if (hours <= 10) return '$hours ساعات و$rest دقيقة';
  return '$hours ساعة و$rest دقيقة';
}

String formatClock(int totalSeconds) {
  final seconds = totalSeconds.clamp(0, 359999);
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  if (h > 0) return '$h:$mm:$ss';
  return '$m:$ss';
}

String formatBookCount(int count) {
  if (count == 0) return 'لا كتب بعد';
  if (count == 1) return 'كتاب واحد';
  if (count == 2) return 'كتابان';
  if (count <= 10) return '$count كتب';
  return '$count كتابًا';
}

String formatPagesCount(int count) {
  if (count == 1) return 'صفحة واحدة';
  if (count == 2) return 'صفحتان';
  if (count <= 10) return '$count صفحات';
  return '$count صفحة';
}
