import 'utils.dart';

class Book {
  const Book({
    required this.title,
    required this.author,
    required this.category,
    required this.tags,
    required this.description,
    required this.pages,
    required this.rating,
    this.hasAudio = false,
  });

  final String title;
  final String author;
  final String category;
  final List<String> tags;
  final String description;
  final int pages;
  final double rating;
  final bool hasAudio;

  String get id => title;
  int get seed => stableHash(title);
  int get paletteIndex => seed % 16;
  int get motif => (seed ~/ 17) % 8;
  int get readers => 8400 + (seed % 72000) + pages * 41;

  int get audioMinutes {
    if (!hasAudio) return 0;
    final raw = pages * 1.78 + (seed % 55) + 22;
    return ((raw / 5).round() * 5).clamp(60, 1440);
  }

  String get narrator {
    const names = [
      'فارس الحسن',
      'ليلى عبد الرحمن',
      'مهند سليم',
      'ريم القاسم',
      'خالد المنصور',
      'سلمى بدوي',
    ];
    return names[seed % names.length];
  }

  String get initials {
    final parts = author.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts.first.substring(0, 1);
  }
}

class ReaderPage {
  const ReaderPage({
    required this.chapterTitle,
    required this.chapterLabel,
    required this.paragraphs,
    this.chapterStart = false,
  });

  final String chapterTitle;
  final String chapterLabel;
  final List<String> paragraphs;
  final bool chapterStart;
}

class PodcastEpisode {
  const PodcastEpisode({
    required this.number,
    required this.title,
    required this.description,
    required this.minutes,
  });

  final int number;
  final String title;
  final String description;
  final int minutes;
}

class Podcast {
  const Podcast({
    required this.id,
    required this.title,
    required this.host,
    required this.category,
    required this.description,
    required this.episodes,
  });

  final String id;
  final String title;
  final String host;
  final String category;
  final String description;
  final List<PodcastEpisode> episodes;

  int get seed => stableHash('podcast:$id');
  int get paletteIndex => seed % 16;
  int get motif => (seed ~/ 13) % 8;
}

class AudioChapter {
  const AudioChapter({
    required this.title,
    required this.startSeconds,
    required this.durationSeconds,
  });

  final String title;
  final int startSeconds;
  final int durationSeconds;
}

class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.kindLabel,
    required this.description,
    required this.durationSeconds,
    required this.seed,
    this.bookTitle,
    this.podcastId,
    this.episodeNumber,
    this.chapters = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final String kindLabel;
  final String description;
  final int durationSeconds;
  final int seed;
  final String? bookTitle;
  final String? podcastId;
  final int? episodeNumber;
  final List<AudioChapter> chapters;

  int get paletteIndex => seed % 16;
  int get motif => (seed ~/ 17) % 8;
  bool get isPodcast => podcastId != null;
}

class Shelf {
  Shelf({
    required this.id,
    required this.name,
    required this.iconIndex,
    required this.createdAt,
    List<String>? books,
  }) : books = books ?? <String>[];

  final String id;
  String name;
  int iconIndex;
  final DateTime createdAt;
  final List<String> books;
}

class ReadingProgress {
  ReadingProgress({
    required this.pageIndex,
    required this.totalPages,
    required this.updatedAt,
  });

  int pageIndex;
  int totalPages;
  DateTime updatedAt;

  double get fraction {
    if (totalPages <= 0) return 0;
    return ((pageIndex + 1) / totalPages).clamp(0.0, 1.0);
  }

  int get percent => (fraction * 100).round();
}

const List<int> kShelfIconCodes = [
  0xe5c9,
  0xe838,
  0xe51c,
  0xe54c,
  0xe318,
  0xe25b,
];
