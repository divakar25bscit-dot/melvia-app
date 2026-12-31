import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melvia/database/app_database.dart';
import 'package:melvia/database/content_store.dart';
import 'package:melvia/database/favorites_store.dart';
import 'package:melvia/database/local_auth_store.dart';
import 'package:melvia/database/settings_store.dart';
import 'package:melvia/models/content_item.dart';
import 'package:melvia/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.instance.resetForTesting();
  });

  test(
    'Creates core tables and stores content, preferences, and users',
    () async {
      final db = await AppDatabase.instance.database;
      final tableRows = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final tableNames = tableRows.map((row) => row['name']).toSet();
      expect(
        tableNames,
        containsAll([
          'content_categories',
          'content_items',
          'user_preferences',
          'favorites',
          'users',
          'notifications',
          'activity_history',
          'search_history',
        ]),
      );

      final contentStore = ContentStore();
      final items = await contentStore.loadItems();
      expect(items, hasLength(7));
      expect(items.first, isA<ContentItem>());
      expect(items.first.id, 'feat-1');
      expect(await contentStore.loadCategories(), hasLength(5));

      final settingsStore = SettingsStore();
      await settingsStore.saveThemeMode(ThemeMode.dark);
      expect((await settingsStore.load()).themeMode, ThemeMode.dark);

      final auth = AuthService(store: LocalAuthStore());
      await auth.register(
        name: 'Database User',
        email: 'db@example.com',
        password: 'StrongPass@2026',
      );
      final restored = AuthService(store: LocalAuthStore());
      await restored.restoreSession();
      expect(restored.currentUser?.name, 'Database User');
      expect(restored.currentUser?.email, 'db@example.com');
    },
  );

  test('Imports existing SharedPreferences favorites and settings', () async {
    SharedPreferences.setMockInitialValues({
      'melvia_favorite_ids': ['feat-2'],
      'melvia_theme_mode': 'dark',
      'melvia_language_code': 'hi',
      'melvia_notifications_enabled': false,
    });

    expect(await FavoritesStore().loadFavorites(), {'feat-2'});
    final settings = await SettingsStore().load();
    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.languageCode, 'hi');
    expect(settings.notificationsEnabled, isFalse);
  });
}
