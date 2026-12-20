import 'package:flutter_test/flutter_test.dart';
import 'package:load_31_1/main.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Load 31-1'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
