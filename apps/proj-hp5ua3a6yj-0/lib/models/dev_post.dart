enum ContentKind { code, post }

enum FeedFilter { all, code, post }

class Author {
  const Author({
    required this.name,
    required this.handle,
    required this.avatar,
    required this.tone,
  });

  final String name;
  final String handle;
  final String avatar;
  final int tone;
}

class DevPost {
  DevPost({
    required this.id,
    required this.kind,
    required this.author,
    required this.title,
    required this.summary,
    required this.content,
    required this.language,
    required this.tags,
    required this.createdLabel,
    required this.likes,
    this.liked = false,
    this.saved = false,
    this.isMine = false,
    this.isFeatured = false,
  });

  final String id;
  final ContentKind kind;
  final Author author;
  final String title;
  final String summary;
  final String content;
  final String? language;
  final List<String> tags;
  final String createdLabel;
  final bool isMine;
  final bool isFeatured;

  int likes;
  bool liked;
  bool saved;

  bool get isCode => kind == ContentKind.code;

  int get lineCount {
    final normalized = content.trim();
    if (normalized.isEmpty) return 0;
    return normalized.split('\n').length;
  }
}

class PostDraft {
  const PostDraft({
    required this.kind,
    required this.title,
    required this.summary,
    required this.content,
    required this.language,
    required this.tags,
  });

  final ContentKind kind;
  final String title;
  final String summary;
  final String content;
  final String? language;
  final List<String> tags;
}
