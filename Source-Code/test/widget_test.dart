import 'package:flutter_test/flutter_test.dart';

import 'package:melvia/app.dart';

void main() {
  testWidgets('Splash transitions smoothly to onboarding and home', (
    tester,
  ) async {
    await tester.pumpWidget(const MelviaApp());

    // Splash screen content
    expect(find.text('Melvia'), findsOneWidget);
    expect(find.text('Designed for clarity and harmony'), findsOneWidget);

    // Wait for splash timer + transition to onboarding
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Designed for Clarity'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // Tap through onboarding to home
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Stay on Track'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Private by Default'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Melvia'), findsOneWidget);
  });
}
