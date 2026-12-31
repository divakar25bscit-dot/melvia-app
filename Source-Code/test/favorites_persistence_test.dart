import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:melvia/providers/app_state_provider.dart';

void main() {
  test('Favorites persist locally across simulated app restarts', () async {
    SharedPreferences.setMockInitialValues({});

    // First session: loads defaults, adds feat-2, removes rec-1
    final firstSession = AppStateProvider();
    await firstSession.loadPersistedFavorites();
    expect(firstSession.isFavorite('feat-1'), isTrue);
    expect(firstSession.isFavorite('rec-1'), isTrue);

    firstSession.toggleFavorite('feat-2'); // add bookmark
    firstSession.toggleFavorite('rec-1'); // remove bookmark
    await Future<void>.delayed(Duration.zero);

    // Simulated restart: fresh AppStateProvider reads persisted storage
    final secondSession = AppStateProvider();
    await secondSession.loadPersistedFavorites();
    expect(secondSession.isFavorite('feat-1'), isTrue);
    expect(secondSession.isFavorite('feat-2'), isTrue);
    expect(secondSession.isFavorite('rec-1'), isFalse);
  });
}
