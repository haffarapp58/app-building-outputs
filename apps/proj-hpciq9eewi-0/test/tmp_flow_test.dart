import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/widgets/common.dart';

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.textScaleFactorTestValue = 1.35;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(const MyLibraryApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home at 135 percent', (tester) async {
    await pumpApp(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('library details reader settings index celebration', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('المكتبة').last);
    await tester.pumpAndSettle();
    expect(find.text('كل الكتب'), findsOneWidget);

    await tester.tap(find.byType(BookCard).first);
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل الكتاب'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -2600));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 2600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('1 / 10'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 10'), findsOneWidget);

    await tester.tap(find.byTooltip('إعدادات القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('لون الصفحة'), findsOneWidget);
    await tester.tap(find.text('سيبيا'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('الفهرس والعلامات'));
    await tester.pumpAndSettle();
    expect(find.text('الفهرس والعلامات'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('صفحة 10'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('صفحة 10'));
    await tester.pumpAndSettle();
    expect(find.text('أنهيت الكتاب'), findsOneWidget);

    await tester.tap(find.text('أنهيت الكتاب'));
    await tester.pumpAndSettle();
    expect(find.text('أحسنت!'), findsOneWidget);
    expect(find.text('أكملت قراءة الكتاب'), findsOneWidget);

    await tester.ensureVisible(find.text('اكتشف كتابًا جديدًا'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اكتشف كتابًا جديدًا'));
    await tester.pumpAndSettle();
    expect(find.text('كل الكتب'), findsOneWidget);
  });

  testWidgets('details download and shelf sheet', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('المكتبة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BookCard).first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('تحميل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تحميل'));
    await tester.pumpAndSettle();
    expect(find.text('تحميل الكتاب'), findsOneWidget);
    await tester.tap(find.text('النسخة النصية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.textContaining('تم الحفظ'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أضف لرفّ'));
    await tester.pumpAndSettle();
    expect(find.text('أضف إلى رفّ'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'قراءات الليل');
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('إنشاء الرف وإضافة الكتاب'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء الرف وإضافة الكتاب'));
    await tester.pumpAndSettle();
    expect(find.text('في رفّ'), findsOneWidget);
  });

  testWidgets('audio podcast player', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('استمع').last);
    await tester.pumpAndSettle();
    expect(find.text('كتب صوتية'), findsOneWidget);
    await tester.tap(find.text('بودكاست'));
    await tester.pumpAndSettle();
    expect(find.textContaining('بودكاست عربي مختار'), findsOneWidget);

    await tester.tap(find.text('حبر وظل').last);
    await tester.pumpAndSettle();
    expect(find.text('الحلقات'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('لماذا نعود إلى الروايات القديمة؟'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('لماذا نعود إلى الروايات القديمة؟'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('يُستمع الآن'), findsOneWidget);
    await tester.tap(find.byTooltip('إغلاق المشغل'));
    await tester.pumpAndSettle();
  });

  testWidgets('profile shelves settings search', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('رفوفي').last);
    await tester.pumpAndSettle();
    expect(find.text('رفّك الخاص'), findsOneWidget);

    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رفوفي').at(0));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('أنشئ رفًّا جديدًا'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('أنشئ رفًّا جديدًا'));
    await tester.pumpAndSettle();
    expect(find.text('رفّ جديد'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'كتب السفر');
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('إنشاء الرفّ'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء الرفّ'));
    await tester.pumpAndSettle();
    expect(find.text('كتب السفر'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('كتب السفر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كتب السفر'));
    await tester.pumpAndSettle();
    expect(find.text('هذا الرفّ فارغ'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('مظهر التطبيق'), findsOneWidget);
    await tester.tap(find.text('فاتح'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('مظهر التطبيق'))).brightness, Brightness.light);
    await tester.scrollUntilVisible(find.text('تم'), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الرئيسية').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('البحث في المكتبة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نجيب محفوظ').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('نتائج البحث'), findsOneWidget);
    await tester.tap(find.byTooltip('تصفية البحث'));
    await tester.pumpAndSettle();
    expect(find.text('تصفية البحث'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('كتب صوتية فقط'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('كتب صوتية فقط').last);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('عرض النتائج'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('عرض النتائج'));
    await tester.pumpAndSettle();
    expect(find.text('كتب صوتية فقط'), findsOneWidget);
  });
}
