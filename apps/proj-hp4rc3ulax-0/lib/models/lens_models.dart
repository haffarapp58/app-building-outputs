import 'package:flutter/material.dart';

enum PhotoScene { golden, coast, neon, portrait, desert, bloom, street, studio }

class Creator {
  Creator({
    required this.id,
    required this.name,
    required this.handle,
    required this.emoji,
    required this.bio,
    required this.followers,
    required this.following,
    required this.palette,
    required this.storyScene,
    required this.storyLine,
  });

  final String id;
  String name;
  final String handle;
  final String emoji;
  String bio;
  int followers;
  final int following;
  final List<Color> palette;
  final PhotoScene storyScene;
  final String storyLine;
}

class Comment {
  const Comment({
    required this.id,
    required this.authorId,
    required this.text,
    required this.timeLabel,
  });

  final String id;
  final String authorId;
  final String text;
  final String timeLabel;
}

class Post {
  Post({
    required this.id,
    required this.creatorId,
    required this.title,
    required this.caption,
    required this.tags,
    required this.category,
    required this.scene,
    required this.location,
    required this.timeLabel,
    required this.likes,
    List<Comment>? comments,
  }) : comments = comments ?? <Comment>[];

  final String id;
  final String creatorId;
  final String title;
  final String caption;
  final List<String> tags;
  final String category;
  final PhotoScene scene;
  final String location;
  final String timeLabel;
  int likes;
  final List<Comment> comments;
}

class Reel {
  Reel({
    required this.id,
    required this.creatorId,
    required this.title,
    required this.caption,
    required this.tag,
    required this.scene,
    required this.sound,
    required this.likes,
    List<Comment>? comments,
  }) : comments = comments ?? <Comment>[];

  final String id;
  final String creatorId;
  final String title;
  final String caption;
  final String tag;
  final PhotoScene scene;
  final String sound;
  int likes;
  final List<Comment> comments;
}
