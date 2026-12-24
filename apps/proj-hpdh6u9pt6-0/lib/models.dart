class Chapter {
  final String title;
  final List<String> paragraphs;
  const Chapter(this.title, this.paragraphs);
}

class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final int pages;
  final double rating;
  final List<Chapter> chapters;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.pages,
    required this.rating,
    required this.chapters,
  });

  String get fullText => chapters
      .map((c) => '${c.title}\n${c.paragraphs.join('\n')}')
      .join('\n\n');

  int get wordCount =>
      chapters.fold(0, (sum, c) => sum + c.paragraphs.join(' ').split(' ').length);

  int get readingMinutes => (wordCount / 180).ceil().clamp(3, 900);
}

class Audiobook {
  final String id;
  final String title;
  final String author;
  final String narrator;
  final String category;
  final String description;
  final int seconds;

  const Audiobook({
    required this.id,
    required this.title,
    required this.author,
    required this.narrator,
    required this.category,
    required this.description,
    required this.seconds,
  });
}

class PodcastEpisode {
  final String id;
  final String show;
  final String title;
  final String host;
  final String category;
  final String description;
  final int seconds;

  const PodcastEpisode({
    required this.id,
    required this.show,
    required this.title,
    required this.host,
    required this.category,
    required this.description,
    required this.seconds,
  });
}

class Shelf {
  String id;
  String name;
  List<String> bookIds;
  int colorIndex;

  Shelf({
    required this.id,
    required this.name,
    List<String>? bookIds,
    this.colorIndex = 0,
  }) : bookIds = bookIds ?? <String>[];
}

class BookProgress {
  double fraction;
  int chapter;
  DateTime updatedAt;

  BookProgress({
    required this.fraction,
    required this.chapter,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();
}
