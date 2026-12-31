import '../models/content_item.dart';
import 'app_database.dart';

class ContentStore {
  ContentStore({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<ContentCategory>> loadCategories() async {
    final db = await _database.database;
    final rows = await db.query('content_categories', orderBy: 'label');
    return rows.map(ContentCategory.fromDatabaseMap).toList();
  }

  Future<List<ContentItem>> loadItems() async {
    final db = await _database.database;
    final rows = await db.query(
      'content_items',
      orderBy: 'is_featured DESC, rowid ASC',
    );
    return rows.map(ContentItem.fromDatabaseMap).toList();
  }

  Future<ContentItem?> findItem(String id) async {
    final db = await _database.database;
    final rows = await db.query(
      'content_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : ContentItem.fromDatabaseMap(rows.first);
  }

  Future<void> saveItem(ContentItem item) async {
    final db = await _database.database;
    final updated = await db.update(
      'content_items',
      item.toDatabaseMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    if (updated != 0) return;
    await db.insert('content_items', item.toDatabaseMap());
  }
}
