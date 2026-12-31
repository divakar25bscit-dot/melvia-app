import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import 'app_database.dart';

class LocalAuthStore {
  LocalAuthStore({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  static const String _activeUserIdKey = 'active_user_id';

  final AppDatabase _database;

  Future<UserModel?> findByEmail(String email) async {
    final db = await _database.database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : UserModel.fromDatabaseMap(rows.first);
  }

  Future<void> saveUser(UserModel user) async {
    final db = await _database.database;
    await db.insert('users', user.toDatabaseMap());
  }

  Future<void> updateUser(UserModel user) async {
    final db = await _database.database;
    await db.update(
      'users',
      user.toDatabaseMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> setActiveUser(UserModel? user) async {
    final db = await _database.database;
    if (user == null) {
      await db.delete(
        'user_preferences',
        where: 'preference_key = ?',
        whereArgs: [_activeUserIdKey],
      );
      return;
    }
    await db.insert('user_preferences', {
      'preference_key': _activeUserIdKey,
      'preference_value': user.id,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<UserModel?> get activeUser async {
    final db = await _database.database;
    final preference = await db.query(
      'user_preferences',
      columns: ['preference_value'],
      where: 'preference_key = ?',
      whereArgs: [_activeUserIdKey],
      limit: 1,
    );
    if (preference.isEmpty) return null;
    final userId = preference.first['preference_value']! as String;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return rows.isEmpty ? null : UserModel.fromDatabaseMap(rows.first);
  }
}
