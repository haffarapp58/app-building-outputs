import 'package:flutter/material.dart';

import 'notes_store.dart';
import 'notes_list_screen.dart';

void main() {
  runApp(NotesApp(store: NotesStore()));
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    return NotesScope(
      store: store,
      child: MaterialApp(
        title: 'Notes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F6BED)),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4F6BED),
            brightness: Brightness.dark,
          ),
        ),
        themeMode: ThemeMode.system,
        home: const NotesListScreen(),
      ),
    );
  }
}
