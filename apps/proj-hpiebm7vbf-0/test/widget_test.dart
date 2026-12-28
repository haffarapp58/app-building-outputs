import 'package:flutter_test/flutter_test.dart';
import 'package:soda_bank/main.dart';

void main() {
  testWidgets('SODA BANK opens on onboarding and navigates to auth', (tester) async {
    await tester.pumpWidget(const SodaBankApp());
    await tester.pumpAndSettle();

    expect(find.text('فتح حساب جديد'), findsOneWidget);
    expect(find.text('لدي حساب • تسجيل الدخول'), findsOneWidget);

    final Finder loginLink = find.text('لدي حساب • تسجيل الدخول');
    await tester.ensureVisible(loginLink);
    await tester.pumpAndSettle();
    await tester.tap(loginLink);
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsWidgets);
  });
}
