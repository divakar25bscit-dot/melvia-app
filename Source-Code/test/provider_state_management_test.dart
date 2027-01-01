import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melvia/database/app_database.dart';
import 'package:melvia/models/content_item.dart';
import 'package:melvia/providers/app_state_provider.dart';
import 'package:melvia/services/home_content_service.dart';
import 'package:provider/provider.dart';

void main() {
  setUp(() => AppDatabase.instance.resetForTesting());

  testWidgets('Selectors skip rebuilds when selected state is unchanged', (
    tester,
  ) async {
    final appState = AppStateProvider();
    addTearDown(appState.dispose);
    var favoriteListBuilds = 0;

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStateProvider>.value(
        value: appState,
        child: MaterialApp(
          home: Selector<AppStateProvider, List<ContentItem>>(
            selector: (_, state) => state.favoriteItems,
            builder: (_, favorites, _) {
              favoriteListBuilds++;
              return Text('${favorites.length}');
            },
          ),
        ),
      ),
    );
    expect(favoriteListBuilds, 1);

    await appState.recordItemOpened(HomeContentService.featuredItems.first);
    await tester.pump();
    expect(favoriteListBuilds, 1);

    await appState.toggleFavorite(appState.allItems.first.id);
    await tester.pump();
    expect(favoriteListBuilds, 2);
  });
}
