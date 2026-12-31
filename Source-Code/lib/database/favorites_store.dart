import 'package:shared_preferences/shared_preferences.dart';

/// Persists bookmarked favorite item IDs locally using SharedPreferences.
class FavoritesStore {
  static const String _storageKey = 'melvia_favorite_ids';
  static const Set<String> defaultSeedIds = {'feat-1', 'rec-1'};

  Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_storageKey)) {
      await prefs.setStringList(_storageKey, defaultSeedIds.toList());
      return Set<String>.from(defaultSeedIds);
    }
    final saved = prefs.getStringList(_storageKey) ?? const <String>[];
    return saved.toSet();
  }

  Future<void> saveFavorites(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, ids.toList());
  }
}
