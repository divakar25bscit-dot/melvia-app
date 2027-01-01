import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melvia/database/app_database.dart';
import 'package:melvia/database/local_auth_store.dart';
import 'package:melvia/providers/app_state_provider.dart';
import 'package:melvia/providers/auth_provider.dart';
import 'package:melvia/screens/profile_screen.dart';
import 'package:melvia/services/auth_service.dart';
import 'package:melvia/services/home_content_service.dart';
import 'package:provider/provider.dart';

void main() {
  setUp(() => AppDatabase.instance.resetForTesting());

  testWidgets('Profile shows account activity and supports editing', (
    tester,
  ) async {
    final auth = AuthProvider(
      authService: AuthService(store: LocalAuthStore()),
    );
    final appState = AppStateProvider();
    addTearDown(auth.dispose);
    addTearDown(appState.dispose);

    await auth.register(
      name: 'Alex Rivera',
      email: 'alex@melvia.app',
      password: 'Melvia@2026',
    );
    await appState.recordItemOpened(HomeContentService.featuredItems.first);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<AppStateProvider>.value(value: appState),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );

    expect(find.text('AR'), findsOneWidget);
    expect(find.text('Account Details'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Opened content'), findsOneWidget);
    expect(find.text('Deep Focus Session'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Alex Morgan');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'alex.morgan@melvia.app',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('alex.morgan@melvia.app'), findsWidgets);
    expect(find.text('AM'), findsOneWidget);
  });
}
