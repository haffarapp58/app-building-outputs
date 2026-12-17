import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/widgets/brand_mark.dart';
import 'package:flutter_app/widgets/tactile_dock.dart';

void main() {
  testWidgets('opens the home feed and primary navigation', (tester) async {
    await tester.pumpWidget(const CodesPostsApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.byType(BrandLockup), findsOneWidget);
    expect(find.byType(TactileDock), findsOneWidget);
    expect(find.text('أفكار تبدأ بسطر.'), findsOneWidget);
    expect(find.text('دالة تنظيف النصوص العربية'), findsOneWidget);
  });

  testWidgets('publishes a code post and opens it from the confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CodesPostsApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('شارك كوداً أو مشاركة جديدة'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'دالة طباعة تجريبية');
    await tester.enterText(fields.at(1), 'وصف قصير للكود');
    await tester.enterText(
      fields.at(2),
      "void main() {\n  print('hello');\n}",
    );
    await tester.pump();

    await tester.tap(find.text('انشر الكود'));
    await tester.pumpAndSettle();

    expect(find.text('تم نشر الكود في الرئيسية.'), findsOneWidget);
    await tester.tap(find.text('عرض'));
    await tester.pumpAndSettle();

    expect(find.text('دالة طباعة تجريبية'), findsOneWidget);
    expect(find.textContaining('void main()'), findsOneWidget);
  });

  testWidgets('renders every primary surface at 135% text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const CodesPostsApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'home');

    await tester.tap(find.text('محفوظات'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'saved codes');

    await tester.tap(find.text('مشاركات'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'saved posts');

    await tester.tap(find.text('ملفي'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'profile mine');

    await tester.tap(find.text('أعجبتني'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'profile liked');

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('شارك كوداً أو مشاركة جديدة'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'compose code');

    await tester.tap(find.text('مشاركة'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'compose post');

    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('دالة تنظيف النصوص العربية'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'detail');
  });
}
