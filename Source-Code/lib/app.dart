import 'package:material_ui/material_ui.dart';

import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'themes/app_theme.dart';

class MelviaApp extends StatefulWidget {
  const MelviaApp({super.key, this.authProvider});

  final AuthProvider? authProvider;

  @override
  State<MelviaApp> createState() => _MelviaAppState();
}

class _MelviaAppState extends State<MelviaApp> {
  late final AuthProvider _authProvider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.authProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
  }

  @override
  void dispose() {
    if (_ownsProvider) _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      notifier: _authProvider,
      child: MaterialApp(
        title: 'Melvia',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
      ),
    );
  }
}
