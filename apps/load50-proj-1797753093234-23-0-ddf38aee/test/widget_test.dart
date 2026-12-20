import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_23_0/app.dart';
import 'package:load_23_0/widgets/loading_scaffold.dart';

void main() {
  testWidgets('habit tracker shows a daily checklist', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitApp());
    expect(find.byType(LoadingScaffold), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Drink water'),
      140,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Drink water'), findsOneWidget);
  });
}
