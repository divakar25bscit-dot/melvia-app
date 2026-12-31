import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'app_database.dart';
import '../models/database_records.dart';

class FavoritesStore {
  FavoritesStore({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  static const Set<String> defaultSeedIds = {'feat-1', 'rec-1'};
  static const String _initializedKey = 'favorites_initialized';
  static const String _legacyStorageKey = 'melvia_favorite_ids';

  final AppDatabase _database;

  Future<Set<String>> loadFavorites() async {
    final db = await _database.database;
    final initialized = await db.query(
      'user_preferences',
      columns: ['preference_value'],
      where: 'preference_key = ?',
      whereArgs: [_initializedKey],
      limit: 1,
    );
    if (initialized.isEmpty) {
      final legacyPreferences = await SharedPreferences.getInstance();
      final legacyFavorites = legacyPreferences.getStringList(
        _legacyStorageKey,
      );
      final initialIds = legacyFavorites == null
          ? defaultSeedIds
          : legacyFavorites.toSet();
      final knownRows = await db.query('content_items', columns: ['id']);
      final knownIds = knownRows.map((row) => row['id']! as String).toSet();
      final savedAt = DateTime.now();
      for (final id in initialIds.intersection(knownIds)) {
        await db.insert(
          'favorites',
          FavoriteRecord(itemId: id, savedAt: savedAt).toDatabaseMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await db.insert('user_preferences', {
        'preference_key': _initializedKey,
        'preference_value': 'true',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    final rows = await db.query(
      'favorites',
      columns: ['item_id', 'saved_at'],
      orderBy: 'saved_at DESC',
    );
    return rows
        .map((row) => FavoriteRecord.fromDatabaseMap(row).itemId)
        .toSet();
  }

  Future<void> saveFavorites(Set<String> ids) async {
    final db = await _database.database;
    await db.transaction((transaction) async {
      await transaction.delete('favorites');
      final savedAt = DateTime.now();
      for (final id in ids) {
        await transaction.insert(
          'favorites',
          FavoriteRecord(itemId: id, savedAt: savedAt).toDatabaseMap(),
        );
      }
      await transaction.insert('user_preferences', {
        'preference_key': _initializedKey,
        'preference_value': 'true',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
