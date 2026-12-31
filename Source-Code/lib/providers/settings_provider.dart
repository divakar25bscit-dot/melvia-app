import 'package:material_ui/material_ui.dart';

import '../database/settings_store.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SettingsStore? settingsStore})
    : _settingsStore = settingsStore ?? SettingsStore();

  final SettingsStore _settingsStore;

  ThemeMode _themeMode = ThemeMode.system;
  String _languageCode = 'en';
  bool _notificationsEnabled = true;
  bool _dailyRemindersEnabled = true;
  bool _weeklySummaryEnabled = true;

  ThemeMode get themeMode => _themeMode;
  String get languageCode => _languageCode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get dailyRemindersEnabled => _dailyRemindersEnabled;
  bool get weeklySummaryEnabled => _weeklySummaryEnabled;

  Future<void> loadSettings() async {
    final saved = await _settingsStore.load();
    _themeMode = saved.themeMode;
    _languageCode = saved.languageCode;
    _notificationsEnabled = saved.notificationsEnabled;
    _dailyRemindersEnabled = saved.dailyRemindersEnabled;
    _weeklySummaryEnabled = saved.weeklySummaryEnabled;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
    await _settingsStore.saveThemeMode(value);
  }

  Future<void> setLanguageCode(String value) async {
    if (_languageCode == value) return;
    _languageCode = value;
    notifyListeners();
    await _settingsStore.saveLanguageCode(value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    notifyListeners();
    await _settingsStore.saveNotificationsEnabled(value);
  }

  Future<void> setDailyRemindersEnabled(bool value) async {
    if (_dailyRemindersEnabled == value) return;
    _dailyRemindersEnabled = value;
    notifyListeners();
    await _settingsStore.saveDailyRemindersEnabled(value);
  }

  Future<void> setWeeklySummaryEnabled(bool value) async {
    if (_weeklySummaryEnabled == value) return;
    _weeklySummaryEnabled = value;
    notifyListeners();
    await _settingsStore.saveWeeklySummaryEnabled(value);
  }
}

class SettingsScope extends InheritedNotifier<SettingsProvider> {
  const SettingsScope({
    super.key,
    required SettingsProvider super.notifier,
    required super.child,
  });

  static SettingsProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope not found in widget tree');
    return scope!.notifier!;
  }
}
