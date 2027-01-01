import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melvia/database/app_database.dart';
import 'package:melvia/providers/app_state_provider.dart';
import 'package:melvia/screens/notifications_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.instance.resetForTesting();
  });

  testWidgets('Notifications can be read and cleared', (tester) async {
    final appState = AppStateProvider();
    addTearDown(appState.dispose);
    await appState.loadPersistedData();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStateProvider>.value(
        value: appState,
        child: const MaterialApp(home: NotificationsScreen()),
      ),
    );

    expect(find.text('Daily Focus Ready'), findsOneWidget);
    expect(find.text('5 min ago'), findsOneWidget);
    expect(appState.unreadCount, 2);

    await tester.tap(find.text('Daily Focus Ready'));
    await tester.pumpAndSettle();
    expect(appState.notifications.first.isRead, isTrue);
    expect(appState.unreadCount, 1);

    await tester.tap(find.byTooltip('Clear notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Clear notifications?'), findsOneWidget);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();

    expect(appState.notifications, isEmpty);
    expect(appState.unreadCount, 0);
    expect(find.text("You're all caught up"), findsOneWidget);

    final restored = AppStateProvider();
    addTearDown(restored.dispose);
    await restored.loadPersistedData();
    expect(restored.notifications, isEmpty);
  });
}
