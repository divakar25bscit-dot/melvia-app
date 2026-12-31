import 'package:sqflite/sqflite.dart';

import '../models/app_activity.dart';
import 'app_database.dart';

class AppHistoryStore {
  AppHistoryStore({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  static const String _searchInitializedKey = 'search_history_initialized';
  static const int _activityLimit = 20;

  final AppDatabase _database;

  Future<List<AppActivity>> loadActivityHistory() async {
    final db = await _database.database;
    final rows = await db.query(
      'activity_history',
      orderBy: 'occurred_at DESC, id DESC',
      limit: _activityLimit,
    );
    return rows.map(AppActivity.fromDatabaseMap).toList();
  }

  Future<void> addActivity(AppActivity activity) async {
    final db = await _database.database;
    await db.transaction((transaction) async {
      await transaction.insert('activity_history', activity.toDatabaseMap());
      await transaction.rawDelete(
        '''
        DELETE FROM activity_history
        WHERE id NOT IN (
          SELECT id FROM activity_history
          ORDER BY occurred_at DESC, id DESC
          LIMIT ?
        )
      ''',
        [_activityLimit],
      );
    });
  }

  Future<void> clearActivityHistory() async {
    final db = await _database.database;
    await db.delete('activity_history');
  }

  Future<List<String>> loadSearchHistory(List<String> defaults) async {
    final db = await _database.database;
    final initialized = await db.query(
      'user_preferences',
      columns: ['preference_value'],
      where: 'preference_key = ?',
      whereArgs: [_searchInitializedKey],
      limit: 1,
    );
    if (initialized.isEmpty) {
      await saveSearchHistory(defaults);
    }

    final rows = await db.query('search_history', orderBy: 'position');
    return rows.map((row) => row['query']! as String).toList();
  }

  Future<void> saveSearchHistory(List<String> queries) async {
    final db = await _database.database;
    await db.transaction((transaction) async {
      await transaction.delete('search_history');
      final timestamp = DateTime.now().toIso8601String();
      for (var index = 0; index < queries.length; index++) {
        await transaction.insert('search_history', {
          'query': queries[index],
          'searched_at': timestamp,
          'position': index,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await transaction.insert('user_preferences', {
        'preference_key': _searchInitializedKey,
        'preference_value': 'true',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
