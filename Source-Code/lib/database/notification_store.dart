import 'package:sqflite/sqflite.dart';

import '../models/melvia_notification.dart';
import 'app_database.dart';

class NotificationStore {
  NotificationStore({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  static const String _initializedKey = 'notifications_initialized';

  final AppDatabase _database;

  Future<List<MelviaNotification>> load(
    List<MelviaNotification> initialNotifications,
  ) async {
    final db = await _database.database;
    final initialized = await db.query(
      'user_preferences',
      columns: ['preference_value'],
      where: 'preference_key = ?',
      whereArgs: [_initializedKey],
      limit: 1,
    );
    if (initialized.isEmpty) {
      final batch = db.batch();
      for (final notification in initialNotifications) {
        batch.insert(
          'notifications',
          notification.toDatabaseMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      batch.insert('user_preferences', {
        'preference_key': _initializedKey,
        'preference_value': 'true',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await batch.commit(noResult: true);
    }

    final rows = await db.query('notifications', orderBy: 'created_at DESC');
    return rows.map(MelviaNotification.fromDatabaseMap).toList();
  }

  Future<void> markRead(String id) async {
    final db = await _database.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markAllRead() async {
    final db = await _database.database;
    await db.update('notifications', {'is_read': 1});
  }

  Future<void> clear() async {
    final db = await _database.database;
    await db.delete('notifications');
  }
}
