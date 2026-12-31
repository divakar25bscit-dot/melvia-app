import 'package:material_ui/material_ui.dart';

import 'providers/app_state_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'themes/app_theme.dart';

class MelviaApp extends StatefulWidget {
  const MelviaApp({
    super.key,
    this.authProvider,
    this.appStateProvider,
  });

  final AuthProvider? authProvider;
  final AppStateProvider? appStateProvider;

  @override
  State<MelviaApp> createState() => _MelviaAppState();
}

class _MelviaAppState extends State<MelviaApp> {
  late final AuthProvider _authProvider;
  late final AppStateProvider _appStateProvider;
  late final bool _ownsAuth;
  late final bool _ownsAppState;

  @override
  void initState() {
    super.initState();
    _ownsAuth = widget.authProvider == null;
    _ownsAppState = widget.appStateProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
    _appStateProvider = widget.appStateProvider ?? AppStateProvider();
    _appStateProvider.loadPersistedFavorites();
  }

  @override
  void dispose() {
    if (_ownsAuth) _authProvider.dispose();
    if (_ownsAppState) _appStateProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      notifier: _authProvider,
      child: AppStateScope(
        notifier: _appStateProvider,
        child: MaterialApp(
          title: 'Melvia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
