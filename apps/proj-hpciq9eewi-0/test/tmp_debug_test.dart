import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('debug shelf tap', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MyLibraryApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('رفوفي').last);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رفوفي').at(0));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('أنشئ رفًّا جديدًا'), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('أنشئ رفًّا جديدًا'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'كتب السفر');
    await tester.pump();
    await tester.scrollUntilVisible(find.text('إنشاء الرفّ'), 300, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء الرفّ'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    print('shelf texts: ${find.text('كتب السفر').evaluate().length}');
    final target = find.text('كتب السفر');
    print('center=${tester.getCenter(target)}');
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    print('center after ensure=${tester.getCenter(target)}');
    await tester.tap(target);
    await tester.pumpAndSettle();
    print('appbar titles: ${find.byType(AppBar).evaluate().length}');
    for (final e in find.byType(Text).evaluate()) {
      final t = e.widget as Text;
      if ((t.data ?? '').contains('رفّ') || (t.data ?? '').contains('كتب السفر')) {
        print('text: ${t.data}');
      }
    }
  });
}
