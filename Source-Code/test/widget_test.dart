import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melvia/app.dart';
import 'package:melvia/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.instance.resetForTesting();
    await AppDatabase.instance.database;
  });

  testWidgets(
    'Bottom navigation switches across all 5 tabs and preserves state',
    (tester) async {
      await tester.pumpWidget(const MelviaApp());

      // Splash -> Onboarding -> Login -> Register
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      final openRegister = find.text('Create Account');
      await tester.ensureVisible(openRegister);
      await tester.tap(openRegister);
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Alex Rivera');
      await tester.enterText(fields.at(1), 'alex@melvia.app');
      await tester.enterText(fields.at(2), 'Melvia@2026');
      await tester.enterText(fields.at(3), 'Melvia@2026');
      final createButton = find.widgetWithText(FilledButton, 'Create Account');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      // Home dashboard sections
      expect(find.text('Welcome, Alex'), findsOneWidget);
      expect(find.text('Activity Summary'), findsOneWidget);
      expect(find.text('Weekly Goal Progress'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);

      // Search history appears when focused with empty query
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.text('Recent Searches'), findsOneWidget);
      expect(find.text('Focus'), findsWidgets);

      // Multi-keyword matching + real-time suggestions
      await tester.enterText(find.byType(TextField), 'Morning Clarity');
      await tester.pumpAndSettle();
      expect(find.text('Suggestions'), findsOneWidget);
      expect(find.text('Morning Clarity Checklist'), findsWidgets);

      // Switch to Explore, open a category screen, and open an item detail screen
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('Browse Categories'), findsOneWidget);
      await tester.tap(find.text('Focus').first);
      await tester.pumpAndSettle();
      expect(find.text('Focus Content'), findsOneWidget);
      expect(find.text('Deep Focus Session'), findsOneWidget);
      await tester.tap(find.text('Deep Focus Session'));
      await tester.pumpAndSettle();
      expect(find.text('Information'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Related Content'), 200);
      expect(find.text('Related Content'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Gallery and Image Preview
      await tester.tap(find.byTooltip('Gallery'));
      await tester.pumpAndSettle();
      expect(find.text('Gallery'), findsOneWidget);
      expect(find.text('Clarity & Flow'), findsOneWidget);
      await tester.tap(find.text('Clarity & Flow'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.byTooltip('Zoom in'), findsOneWidget);
      await tester.tap(find.byTooltip('Close preview'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Media Player and test audio/video controls
      await tester.tap(find.byTooltip('Media Player'));
      await tester.pumpAndSettle();
      expect(find.text('Media Player'), findsOneWidget);
      expect(find.text('Calm Ocean Breathing'), findsWidgets);
      await tester.tap(find.byTooltip('Play'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byTooltip('Pause'), findsOneWidget);
      await tester.tap(find.byTooltip('Stop'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Play'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mute'));
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Video'));
      await tester.pumpAndSettle();
      expect(find.text('Guided Mindful Reset'), findsWidgets);
      await tester.tap(find.byTooltip('Fullscreen').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Exit fullscreen'), findsWidgets);
      await tester.tap(find.byTooltip('Exit fullscreen').first);
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Switch to Favorites
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Deep Focus Session'), findsOneWidget);

      // Switch to Alerts (Notifications) and mark all read
      await tester.tap(find.text('Alerts'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('Mark all read'), findsNothing);

      // Switch to Profile
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Alex Rivera'), findsOneWidget);
      expect(find.text('alex@melvia.app'), findsWidgets);

      // Return to Home and verify search state was preserved
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Morning Clarity Checklist'), findsWidgets);
      expect(find.text('Evening Wind-Down'), findsNothing);
    },
  );
}
