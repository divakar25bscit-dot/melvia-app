import 'package:material_ui/material_ui.dart';

import 'screens/splash_screen.dart';
import 'themes/app_theme.dart';

class MelviaApp extends StatelessWidget {
  const MelviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Melvia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}
