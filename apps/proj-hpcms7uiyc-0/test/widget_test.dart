import 'package:daily_spend/main.dart';
import 'package:daily_spend/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('smoke: home, add expense, tabs and theme at 135% text', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
    });

    final store = ExpenseStore.seeded();
    await tester.pumpWidget(DailySpendApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('مصاريفي'), findsOneWidget);
    expect(find.text('مصروف اليوم'), findsOneWidget);

    final before = store.todayTotal;
    await tester.tap(find.byKey(const Key('dock-add')));
    await tester.pumpAndSettle();
    expect(find.text('مصروف جديد'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('amount-field')), '12.50');
    await tester.enterText(find.byKey(const Key('note-field')), 'اختبار سريع');
    await tester.tap(find.byKey(const Key('save-expense')));
    await tester.pumpAndSettle();

    expect(find.text('تمت إضافة المصروف'), findsOneWidget);
    expect(store.todayTotal, closeTo(before + 12.5, 0.001));

    await tester.tap(find.text('التقارير'));
    await tester.pumpAndSettle();
    expect(find.text('إجمالي المصروفات'), findsOneWidget);

    await tester.tap(find.text('السجل'));
    await tester.pumpAndSettle();
    expect(find.text('كل مصروف، بتفاصيله.'), findsOneWidget);

    await tester.tap(find.byTooltip('التبديل إلى الوضع الداكن'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('التبديل إلى الوضع الفاتح'), findsOneWidget);
  });
}
