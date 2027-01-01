import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melvia/database/app_database.dart';
import 'package:melvia/providers/app_state_provider.dart';
import 'package:melvia/providers/auth_provider.dart';
import 'package:melvia/providers/settings_provider.dart';
import 'package:melvia/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.instance.resetForTesting();
  });

  testWidgets('Settings apply and persist theme, alerts, and language', (
    tester,
  ) async {
    final appState = AppStateProvider();
    final auth = AuthProvider();
    final settings = SettingsProvider();
    addTearDown(appState.dispose);
    addTearDown(auth.dispose);
    addTearDown(settings.dispose);
    await settings.loadSettings();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<AppStateProvider>.value(value: appState),
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(settings.themeMode, ThemeMode.dark);

    final notificationsToggle = find.widgetWithText(
      SwitchListTile,
      'Notifications',
    );
    await tester.ensureVisible(notificationsToggle);
    await tester.tap(notificationsToggle);
    await tester.pumpAndSettle();
    expect(settings.notificationsEnabled, isFalse);

    final languagePicker = find.byType(DropdownButton<String>);
    await tester.ensureVisible(languagePicker);
    await tester.tap(languagePicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spanish').last);
    await tester.pumpAndSettle();
    expect(settings.languageCode, 'es');

    final restored = SettingsProvider();
    addTearDown(restored.dispose);
    await restored.loadSettings();
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.notificationsEnabled, isFalse);
    expect(restored.languageCode, 'es');
  });
}
