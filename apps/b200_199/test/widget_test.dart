import 'package:bound_b200_199/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe box lists recipes and opens a detail screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Add recipe'), findsOneWidget);
    expect(find.text('Fluffy Buttermilk Pancakes'), findsOneWidget);

    await tester.tap(find.text('Fluffy Buttermilk Pancakes'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Breakfast'), findsOneWidget);
    expect(find.text('Fluffy Buttermilk Pancakes'), findsOneWidget);
  });
}
