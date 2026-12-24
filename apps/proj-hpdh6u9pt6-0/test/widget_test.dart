import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/widgets/audio_tiles.dart';
import 'package:flutter_app/widgets/book_cover.dart';

void main() {
  testWidgets('smoke: home, library, book details and continuous reader',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyLibraryApp());
    await tester.pumpAndSettle();

    expect(find.text('مكتبة الأدب العربي'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('المكتبة'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('كل التصنيفات'), findsOneWidget);
    expect(find.byType(BookCoverTile), findsWidgets);

    await tester.tap(find.byType(BookCoverTile).first);
    await tester.pumpAndSettle();
    expect(find.text('اقرأ الآن'), findsOneWidget);

    await tester.tap(find.text('اقرأ الآن'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الفصل ١'), findsOneWidget);
    expect(find.textContaining('بلغني أيها الملك السعيد'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('اقرأ الآن'), findsOneWidget);
  });

  testWidgets('audio library: simulated playback pauses and resumes',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyLibraryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('استمع'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(AudiobookTile), findsWidgets);

    await tester.tap(find.byType(AudiobookTile).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    expect(find.textContaining('يُشغَّل الآن'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();
    expect(find.textContaining('متوقف مؤقتًا'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AudiobookTile), findsWidgets);
  });

  testWidgets('reader: settings, resume, completion celebration',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyLibraryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('المكتبة'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BookCoverTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('اقرأ الآن'));
    await tester.pumpAndSettle();

    // Reading settings sheet.
    await tester.tap(find.byTooltip('إعدادات القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('إعدادات القراءة'), findsOneWidget);
    await tester.tap(find.byTooltip('تكبير الخط'));
    await tester.pump();
    await tester.tap(find.text('ورقي'));
    await tester.pump();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('إعدادات القراءة'), findsNothing);

    // Scroll towards the end and finish the book.
    final readerScrollable = find.byType(Scrollable).last;
    await tester.drag(readerScrollable, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.drag(readerScrollable, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.drag(readerScrollable, const Offset(0, -900));
    await tester.pumpAndSettle();

    if (find.text('أحسنت!').evaluate().isEmpty) {
      final finish = find.textContaining('أنهِ الكتاب واحتفل');
      if (finish.evaluate().isNotEmpty) {
        await tester.ensureVisible(finish);
        await tester.pumpAndSettle();
        await tester.tap(finish);
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('أحسنت!'), findsOneWidget);
    expect(find.textContaining('ألف ليلة وليلة'), findsWidgets);

    await tester.tap(find.text('العودة إلى المكتبة'));
    await tester.pumpAndSettle();
    expect(find.text('كل التصنيفات'), findsOneWidget);
  });
}
