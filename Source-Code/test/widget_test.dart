import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melvia/app.dart';

void main() {
  testWidgets(
    'Full flow: splash -> onboarding -> register -> home -> search -> logout',
    (tester) async {
      await tester.pumpWidget(const MelviaApp());

      // Splash screen
      expect(find.text('Melvia'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pumpAndSettle();

      // Onboarding
      expect(find.text('Meet Melvia'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Navigate to registration
      final openRegister = find.text('Create Account');
      await tester.ensureVisible(openRegister);
      await tester.tap(openRegister);
      await tester.pumpAndSettle();

      // Register valid user
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Alex Rivera');
      await tester.enterText(fields.at(1), 'alex@melvia.app');
      await tester.enterText(fields.at(2), 'Melvia@2026');
      await tester.enterText(fields.at(3), 'Melvia@2026');
      final createButton = find.widgetWithText(FilledButton, 'Create Account');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      // Home screen sections
      expect(find.text('Welcome, Alex'), findsOneWidget);
      expect(find.byTooltip('Profile'), findsOneWidget);
      expect(find.text('Featured'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Recently Accessed'), findsOneWidget);
      expect(find.text('Deep Focus Session'), findsOneWidget);

      // Search filters content
      await tester.enterText(find.byType(TextField), 'Morning Clarity');
      await tester.pumpAndSettle();
      expect(find.text('Morning Clarity Checklist'), findsOneWidget);
      expect(find.text('Evening Wind-Down'), findsNothing);

      // Clear search and sign out via profile sheet
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign In'), findsOneWidget);
    },
  );
}
