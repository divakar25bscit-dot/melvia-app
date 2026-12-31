import 'package:flutter_test/flutter_test.dart';

import 'package:melvia/app.dart';

void main() {
  testWidgets('Splash transitions smoothly through onboarding to home', (
    tester,
  ) async {
    await tester.pumpWidget(const MelviaApp());

    // Splash screen content
    expect(find.text('Melvia'), findsOneWidget);
    expect(find.text('Designed for clarity and harmony'), findsOneWidget);

    // Transition to onboarding slide 1 (Intro)
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Meet Melvia'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Slide 2 (Features)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Powerful Features'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Slide 3 (Benefits)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Built for Your Peace of Mind'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Navigate to Home
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Melvia'), findsOneWidget);
  });
}
