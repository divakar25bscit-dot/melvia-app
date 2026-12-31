import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melvia/app.dart';

void main() {
  testWidgets('Full flow: splash -> onboarding -> register -> logout -> login', (
    tester,
  ) async {
    await tester.pumpWidget(const MelviaApp());

    // Splash screen
    expect(find.text('Melvia'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    // Onboarding
    expect(find.text('Meet Melvia'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // Login screen
    expect(find.text('Sign In'), findsOneWidget);
    final openRegister = find.text('Create Account');
    await tester.ensureVisible(openRegister);
    await tester.tap(openRegister);
    await tester.pumpAndSettle();

    // Registration form validation on empty submit
    final createButton = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);

    // Register valid user
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex Rivera');
    await tester.enterText(fields.at(1), 'alex@melvia.app');
    await tester.enterText(fields.at(2), 'Melvia@2026');
    await tester.enterText(fields.at(3), 'Melvia@2026');
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    // Home screen displays authenticated user
    expect(find.text('Welcome, Alex Rivera'), findsOneWidget);

    // Sign out and log back in
    await tester.tap(find.byTooltip('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'alex@melvia.app');
    await tester.enterText(loginFields.at(1), 'WrongPass1!');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password.'), findsOneWidget);

    await tester.enterText(loginFields.at(1), 'Melvia@2026');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Alex Rivera'), findsOneWidget);
  });
}
