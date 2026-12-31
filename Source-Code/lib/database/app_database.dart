import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'database_factory_stub.dart'
    if (dart.library.io) 'database_factory_io.dart'
    if (dart.library.js_interop) 'database_factory_web.dart'
    as database_factory;
import '../services/home_content_service.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const int schemaVersion = 1;
  static const String databaseName = 'melvia.db';

  Database? _database;
  Future<Database>? _openingDatabase;
  bool _useInMemoryDatabase = false;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;

    final opening = _openingDatabase ??= _openDatabase();
    try {
      return await opening;
    } finally {
      if (identical(_openingDatabase, opening)) _openingDatabase = null;
    }
  }

  Future<Database> _openDatabase() async {
    final databasePath = _useInMemoryDatabase
        ? inMemoryDatabasePath
        : path.join(await getDatabasesPath(), databaseName);
    final opened = await openDatabase(
      databasePath,
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
    );
    await _seedContent(opened);
    _database = opened;
    return opened;
  }

  Future<void> resetForTesting() async {
    await _openingDatabase;
    await _database?.close();
    _database = null;
    _useInMemoryDatabase = true;
  }

  Future<void> usePersistentDatabase() async {
    await _openingDatabase;
    await _database?.close();
    _database = null;
    _useInMemoryDatabase = false;
  }

  Future<void> close() async {
    await _openingDatabase;
    await _database?.close();
    _database = null;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE content_categories (
        id TEXT PRIMARY KEY,
        label TEXT NOT NULL,
        icon_code_point INTEGER NOT NULL,
        icon_font_family TEXT,
        icon_font_package TEXT,
        color INTEGER NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        image_path TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE content_items (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        category_id TEXT NOT NULL REFERENCES content_categories(id),
        meta_label TEXT NOT NULL,
        icon_code_point INTEGER NOT NULL,
        icon_font_family TEXT,
        icon_font_package TEXT,
        accent_color INTEGER NOT NULL,
        is_featured INTEGER NOT NULL DEFAULT 0,
        last_accessed TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE user_preferences (
        preference_key TEXT PRIMARY KEY,
        preference_value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE favorites (
        item_id TEXT PRIMARY KEY REFERENCES content_items(id) ON DELETE CASCADE,
        saved_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        created_at TEXT NOT NULL,
        photo_bytes BLOB
      )
    ''');
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        icon_code_point INTEGER NOT NULL,
        icon_font_family TEXT,
        icon_font_package TEXT,
        accent_color INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE activity_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        occurred_at TEXT NOT NULL,
        icon_code_point INTEGER NOT NULL,
        icon_font_family TEXT,
        icon_font_package TEXT,
        accent_color INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE search_history (
        query TEXT PRIMARY KEY COLLATE NOCASE,
        searched_at TEXT NOT NULL,
        position INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX activity_history_occurred_at '
      'ON activity_history(occurred_at DESC)',
    );
    await db.execute(
      'CREATE INDEX content_items_category_id ON content_items(category_id)',
    );
  }

  Future<void> _seedContent(Database db) async {
    final batch = db.batch();
    for (final category in HomeContentService.categories) {
      batch.insert(
        'content_categories',
        category.toDatabaseMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final item in [
      ...HomeContentService.featuredItems,
      ...HomeContentService.initialRecentItems,
    ]) {
      batch.insert(
        'content_items',
        item.toDatabaseMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }
}

Future<void> configureDatabaseFactory() =>
    database_factory.configureDatabaseFactory();
