import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/book_detail_screen.dart';
import 'package:flutter_app/screens/library_screen.dart';
import 'package:flutter_app/screens/reader_screen.dart';
import 'package:flutter_app/screens/shelf_detail_screen.dart';
import 'package:flutter_app/screens/shelves_screen.dart';
import 'package:flutter_app/widgets/common.dart';

void main() {
  testWidgets('smoke: browse the library, read a page, and open a shelf', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    Finder navItem(String label) => find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        );

    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مكتبة الأدب العربي'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(navItem('المكتبة'));
    await tester.pumpAndSettle();
    final Finder library = find.byType(LibraryScreen);
    final Finder libraryCard = find
        .descendant(of: library, matching: find.byType(BookListCard))
        .first;
    expect(
      find.descendant(of: libraryCard, matching: find.text('فتح الأندلس')),
      findsWidgets,
    );

    await tester.tap(libraryCard);
    await tester.pumpAndSettle();
    final Finder detail = find.byType(BookDetailScreen);
    expect(
      find.descendant(of: detail, matching: find.text('ابدأ القراءة')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: detail, matching: find.text('ابدأ القراءة')),
    );
    await tester.pumpAndSettle();
    final Finder reader = find.byType(ReaderScreen);
    expect(
      find.descendant(of: reader, matching: find.textContaining('صفحة 1 من')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: reader, matching: find.byTooltip('إغلاق القارئ')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: detail, matching: find.text('تابع القراءة')),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find
            .descendant(of: library, matching: find.byType(BookListCard))
            .first,
        matching: find.text('فتح الأندلس'),
      ),
      findsWidgets,
    );

    await tester.tap(navItem('رفوفي'));
    await tester.pumpAndSettle();
    final Finder shelves = find.byType(ShelvesScreen);
    expect(
      find.descendant(of: shelves, matching: find.text('أقرأ الآن')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: shelves, matching: find.text('أقرأ الآن')),
    );
    await tester.pumpAndSettle();
    final Finder shelfDetail = find.byType(ShelfDetailScreen);
    expect(
      find.descendant(
        of: find
            .descendant(of: shelfDetail, matching: find.byType(BookListCard))
            .first,
        matching: find.text('فتح الأندلس'),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: shelfDetail,
        matching: find.textContaining('رف جاهز من المكتبة'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
