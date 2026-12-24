import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/shelf_picker.dart';
import 'audio_player_screen.dart';
import 'reader_screen.dart';

void openReader(BuildContext context, Book book) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => ReaderScreen(book: book)),
  );
}

void openBookDetail(BuildContext context, Book book) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)),
  );
}

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final favorite = appState.isFavorite(book.id);
        final progress = appState.progressOf(book.id);
        final completed = appState.isCompleted(book.id);
        final started = progress != null && progress.fraction > 0.004;
        final palette = coverPaletteFor(book.id, book.category);
        final related = kBooks
            .where((b) => b.category == book.category && b.id != book.id)
            .take(10)
            .toList();
        Audiobook? audiobook;
        for (final a in kAudiobooks) {
          if (a.title == book.title) {
            audiobook = a;
            break;
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
                onPressed: () {
                  appState.toggleFavorite(book.id);
                  showToast(
                    context,
                    appState.isFavorite(book.id)
                        ? 'أُضيف إلى المفضلة'
                        : 'أُزيل من المفضلة',
                    tone: ToastTone.success,
                  );
                },
                icon: Icon(
                  favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: favorite ? scheme.primary : null,
                ),
              ),
              IconButton(
                tooltip: 'أضف إلى رف',
                onPressed: () => showShelfPicker(context, book),
                icon: const Icon(Icons.bookmark_add_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Color(palette[1]).withValues(alpha: 0.45),
                            Color(palette[1]).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    CoverArt(
                      title: book.title,
                      subtitle: book.author,
                      category: book.category,
                      seedKey: book.id,
                      width: 152,
                      height: 222,
                      radius: 18,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900, height: 1.4),
              ),
              const SizedBox(height: 6),
              Text(
                book.author,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  Tag(label: book.category, icon: categoryIcon(book.category), highlight: true),
                  Tag(label: '${book.pages} صفحة', icon: Icons.menu_book_rounded),
                  Tag(
                    label: book.rating.toStringAsFixed(1),
                    icon: Icons.star_rounded,
                  ),
                  if (completed)
                    const Tag(
                      label: 'مكتمل',
                      icon: Icons.check_circle_rounded,
                    ),
                ],
              ),
              const SizedBox(height: 22),
              if (started && !completed) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.bookmark_rounded,
                              color: scheme.primary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'وصلت إلى ${(progress.fraction * 100).round()}% · الفصل ${progress.chapter + 1}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            'تابع من حيث توقفت',
                            style: theme.textTheme.labelSmall
                                ?.copyWith(color: scheme.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      BookProgressBar(value: progress.fraction),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => openReader(context, book),
                      icon: Icon(
                        completed
                            ? Icons.replay_rounded
                            : (started
                                ? Icons.play_arrow_rounded
                                : Icons.auto_stories_rounded),
                      ),
                      label: Text(
                        completed
                            ? 'إعادة القراءة'
                            : (started ? 'متابعة القراءة' : 'اقرأ الآن'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
                    onPressed: () {
                      appState.toggleFavorite(book.id);
                      showToast(
                        context,
                        appState.isFavorite(book.id)
                            ? 'أُضيف إلى المفضلة'
                            : 'أُزيل من المفضلة',
                        tone: ToastTone.success,
                      );
                    },
                    icon: Icon(
                      favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filledTonal(
                    tooltip: 'أضف إلى رف',
                    onPressed: () => showShelfPicker(context, book),
                    icon: const Icon(Icons.bookmark_add_outlined),
                  ),
                ],
              ),
              if (audiobook != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => openPlayer(
                      context,
                      PlayerTrack.fromAudiobook(audiobook!),
                    ),
                    icon: const Icon(Icons.headphones_rounded),
                    label: Text(
                      'استمع إلى الكتاب الصوتي · ${formatDuration(audiobook.seconds)}',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 26),
              Text(
                'عن الكتاب',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                book.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'الفصول',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    '${book.chapters.length} فصول · نص كامل متصل',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Material(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < book.chapters.length; i++) ...[
                      ListTile(
                        onTap: () => openReader(context, book),
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              scheme.primary.withValues(alpha: 0.16),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        title: Text(
                          book.chapters[i].title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${book.chapters[i].paragraphs.length} فقرات',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (i != book.chapters.length - 1)
                        Divider(
                          height: 1,
                          indent: 56,
                          color: scheme.outlineVariant.withValues(alpha: 0.4),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text(
                'من ${book.category}',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 258,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: related.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => BookCoverTile(
                    book: related[i],
                    width: 118,
                    onTap: () => openBookDetail(context, related[i]),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
