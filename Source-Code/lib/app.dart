import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/app_state_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/splash_screen.dart';
import 'themes/app_theme.dart';

class MelviaApp extends StatefulWidget {
  const MelviaApp({
    super.key,
    this.authProvider,
    this.appStateProvider,
    this.settingsProvider,
  });

  final AuthProvider? authProvider;
  final AppStateProvider? appStateProvider;
  final SettingsProvider? settingsProvider;

  @override
  State<MelviaApp> createState() => _MelviaAppState();
}

class _MelviaAppState extends State<MelviaApp> {
  late final AuthProvider _authProvider;
  late final AppStateProvider _appStateProvider;
  late final bool _ownsAuth;
  late final bool _ownsAppState;
  late final SettingsProvider _settingsProvider;
  late final bool _ownsSettings;

  @override
  void initState() {
    super.initState();
    _ownsAuth = widget.authProvider == null;
    _ownsAppState = widget.appStateProvider == null;
    _ownsSettings = widget.settingsProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
    _appStateProvider = widget.appStateProvider ?? AppStateProvider();
    _settingsProvider = widget.settingsProvider ?? SettingsProvider();
    _initializeProviders();
  }

  Future<void> _initializeProviders() async {
    await _authProvider.restoreSession();
    await _appStateProvider.loadPersistedData();
    await _settingsProvider.loadSettings();
  }

  @override
  void dispose() {
    if (_ownsAuth) _authProvider.dispose();
    if (_ownsAppState) _appStateProvider.dispose();
    if (_ownsSettings) _settingsProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<AppStateProvider>.value(
          value: _appStateProvider,
        ),
        ChangeNotifierProvider<SettingsProvider>.value(
          value: _settingsProvider,
        ),
      ],
      child: Selector<SettingsProvider, ThemeMode>(
        selector: (_, settings) => settings.themeMode,
        builder: (context, themeMode, _) => MaterialApp(
          title: 'Melvia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
