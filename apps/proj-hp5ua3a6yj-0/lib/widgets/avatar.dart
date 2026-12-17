import 'package:flutter/material.dart';

import '../models/dev_post.dart';
import '../theme/app_theme.dart';

class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({super.key, required this.author, this.size = 40});

  final Author author;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.tone(author.tone),
          shape: BoxShape.circle,
          border: Border.all(color: p.line.withValues(alpha: 0.7)),
        ),
        child: Text(
          author.avatar,
          textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: size * 0.46, height: 1.1),
        ),
      ),
    );
  }
}
