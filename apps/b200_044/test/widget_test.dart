import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_044/main.dart';

void main() {
  testWidgets('recipe box shows the list and a seeded recipe', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Fluffy Banana Pancakes'), findsOneWidget);
    expect(find.text('Add recipe'), findsOneWidget);
  });
}
