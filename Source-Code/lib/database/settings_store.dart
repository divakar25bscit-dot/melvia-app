import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm, Database;

import 'app_database.dart';
import '../models/database_records.dart';

class SavedAppSettings {
  const SavedAppSettings({
    this.themeMode = ThemeMode.system,
    this.languageCode = 'en',
    this.notificationsEnabled = true,
    this.dailyRemindersEnabled = true,
    this.weeklySummaryEnabled = true,
  });

  final ThemeMode themeMode;
  final String languageCode;
  final bool notificationsEnabled;
  final bool dailyRemindersEnabled;
  final bool weeklySummaryEnabled;
}

class SettingsStore {
  SettingsStore({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  static const _themeModeKey = 'theme_mode';
  static const _languageCodeKey = 'language_code';
  static const _notificationsEnabledKey = 'notifications_enabled';
  static const _dailyRemindersKey = 'daily_reminders_enabled';
  static const _weeklySummaryKey = 'weekly_summary_enabled';
  static const _migratedKey = 'legacy_settings_migrated';

  final AppDatabase _database;

  Future<SavedAppSettings> load() async {
    final db = await _database.database;
    await _migrateLegacySettings(db);
    final rows = await db.query('user_preferences');
    final values = Map<String, String>.fromEntries(
      rows
          .map(UserPreference.fromDatabaseMap)
          .map((preference) => MapEntry(preference.key, preference.value)),
    );
    return SavedAppSettings(
      themeMode: _themeModeFromString(values[_themeModeKey]),
      languageCode: values[_languageCodeKey] ?? 'en',
      notificationsEnabled: values[_notificationsEnabledKey] != 'false',
      dailyRemindersEnabled: values[_dailyRemindersKey] != 'false',
      weeklySummaryEnabled: values[_weeklySummaryKey] != 'false',
    );
  }

  Future<void> _migrateLegacySettings(Database db) async {
    final migrated = await db.query(
      'user_preferences',
      columns: ['preference_value'],
      where: 'preference_key = ?',
      whereArgs: [_migratedKey],
      limit: 1,
    );
    if (migrated.isNotEmpty) return;

    final legacy = await SharedPreferences.getInstance();
    final oldSettings = <String, String>{
      _themeModeKey: ?legacy.getString('melvia_theme_mode'),
      _languageCodeKey: ?legacy.getString('melvia_language_code'),
      _notificationsEnabledKey: ?legacy
          .getBool('melvia_notifications_enabled')
          ?.toString(),
      _dailyRemindersKey: ?legacy
          .getBool('melvia_daily_reminders_enabled')
          ?.toString(),
      _weeklySummaryKey: ?legacy
          .getBool('melvia_weekly_summary_enabled')
          ?.toString(),
    };

    await db.transaction((transaction) async {
      for (final entry in oldSettings.entries) {
        await transaction.insert(
          'user_preferences',
          UserPreference(key: entry.key, value: entry.value).toDatabaseMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await transaction.insert(
        'user_preferences',
        UserPreference(key: _migratedKey, value: 'true').toDatabaseMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    });
  }

  Future<void> saveThemeMode(ThemeMode value) =>
      _save(_themeModeKey, value.name);

  Future<void> saveLanguageCode(String value) => _save(_languageCodeKey, value);

  Future<void> saveNotificationsEnabled(bool value) =>
      _save(_notificationsEnabledKey, '$value');

  Future<void> saveDailyRemindersEnabled(bool value) =>
      _save(_dailyRemindersKey, '$value');

  Future<void> saveWeeklySummaryEnabled(bool value) =>
      _save(_weeklySummaryKey, '$value');

  Future<void> _save(String key, String value) async {
    final db = await _database.database;
    await db.insert(
      'user_preferences',
      UserPreference(key: key, value: value).toDatabaseMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  ThemeMode _themeModeFromString(String? value) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }
}
