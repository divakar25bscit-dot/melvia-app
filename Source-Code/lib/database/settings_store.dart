import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  static const _themeModeKey = 'melvia_theme_mode';
  static const _languageCodeKey = 'melvia_language_code';
  static const _notificationsEnabledKey = 'melvia_notifications_enabled';
  static const _dailyRemindersKey = 'melvia_daily_reminders_enabled';
  static const _weeklySummaryKey = 'melvia_weekly_summary_enabled';

  Future<SavedAppSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    return SavedAppSettings(
      themeMode: _themeModeFromString(preferences.getString(_themeModeKey)),
      languageCode: preferences.getString(_languageCodeKey) ?? 'en',
      notificationsEnabled:
          preferences.getBool(_notificationsEnabledKey) ?? true,
      dailyRemindersEnabled: preferences.getBool(_dailyRemindersKey) ?? true,
      weeklySummaryEnabled: preferences.getBool(_weeklySummaryKey) ?? true,
    );
  }

  Future<void> saveThemeMode(ThemeMode value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeModeKey, value.name);
  }

  Future<void> saveLanguageCode(String value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_languageCodeKey, value);
  }

  Future<void> saveNotificationsEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_notificationsEnabledKey, value);
  }

  Future<void> saveDailyRemindersEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_dailyRemindersKey, value);
  }

  Future<void> saveWeeklySummaryEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_weeklySummaryKey, value);
  }

  ThemeMode _themeModeFromString(String? value) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }
}
