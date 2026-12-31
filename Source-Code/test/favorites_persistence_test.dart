import 'package:flutter_test/flutter_test.dart';
import 'package:melvia/database/app_database.dart';
import 'package:melvia/providers/app_state_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.instance.resetForTesting();
  });

  test('Favorites persist locally across simulated app restarts', () async {
    // First session: loads defaults, adds feat-2, removes rec-1
    final firstSession = AppStateProvider();
    await firstSession.loadPersistedData();
    expect(firstSession.isFavorite('feat-1'), isTrue);
    expect(firstSession.isFavorite('rec-1'), isTrue);

    await Future.wait([
      firstSession.toggleFavorite('feat-2'), // add bookmark
      firstSession.toggleFavorite('rec-1'), // remove bookmark
    ]);

    // Simulated restart: fresh AppStateProvider reads persisted storage
    final secondSession = AppStateProvider();
    await secondSession.loadPersistedData();
    expect(secondSession.isFavorite('feat-1'), isTrue);
    expect(secondSession.isFavorite('feat-2'), isTrue);
    expect(secondSession.isFavorite('rec-1'), isFalse);
  });
}
