import 'package:flutter/material.dart';

import 'content.dart';
import 'models.dart';
import 'screens/book_details_screen.dart';
import 'screens/collection_screen.dart';
import 'screens/player_screen.dart';
import 'screens/podcast_details_screen.dart';
import 'screens/reader_screen.dart';
import 'screens/search_screen.dart';
import 'state.dart';

void openBookDetails(BuildContext context, Book book) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => BookDetailsScreen(book: book)),
  );
}

void openCollection(
  BuildContext context, {
  required String title,
  required List<Book> books,
  String? subtitle,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CollectionScreen(title: title, books: books, subtitle: subtitle),
    ),
  );
}

void openSearch(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
  );
}

void openPodcast(BuildContext context, Podcast podcast) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PodcastDetailsScreen(podcast: podcast)),
  );
}

void startReading(BuildContext context, Book book, {bool restart = false, int? page}) {
  final state = AppScope.read(context);
  final pages = buildReaderPages(book);
  int initial;
  if (page != null) {
    initial = page;
  } else if (restart) {
    state.restartReading(book, pages.length);
    initial = 0;
  } else {
    final existing = state.progressFor(book);
    initial = existing == null ? 0 : existing.pageIndex.clamp(0, pages.length - 1);
    if (existing == null) {
      state.updateReading(book, initial, pages.length);
    }
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ReaderScreen(book: book, initialPage: initial),
    ),
  );
}

void playTrackAndOpen(BuildContext context, AudioTrack track) {
  final state = AppScope.read(context);
  state.selectionHaptic();
  state.playTrack(track);
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const PlayerScreen()),
  );
}

void playBookAudio(BuildContext context, Book book) {
  if (!book.hasAudio) return;
  playTrackAndOpen(context, audioTrackForBook(book));
}
