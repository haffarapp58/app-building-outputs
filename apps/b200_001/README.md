# Bound b200_001 — Notes

A simple Flutter notes app: browse a list of notes, tap one to edit it, or use the
"New note" button to add a note. Notes live in memory (a `ChangeNotifier`), so they
reset when the app restarts. Swipe a note left to delete it.

Runs on Flutter stable 3.47 with Material 3 and follows the system light/dark theme.

To run: `flutter pub get` then `flutter run`. To test: `flutter test`.
