import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

/// Single source of truth for the local SQLite database.
///
/// Offline-first strategy used throughout the app:
///  1. On first launch, tables are seeded from the bundled JSON assets
///     (assets/data/*.json) via each feature's repository.
///  2. If connectivity exists, repositories may refresh specific tables
///     from a trusted API and UPSERT the results here.
///  3. All screens always read from SQLite — never directly from the
///     network — so the app is fully usable with zero connectivity.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    // --- Quran -------------------------------------------------------
    batch.execute('''
      CREATE TABLE surahs (
        id INTEGER PRIMARY KEY,
        name_ar TEXT NOT NULL,
        name_en TEXT NOT NULL,
        ayah_count INTEGER NOT NULL,
        revelation_place TEXT NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE ayahs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        surah_id INTEGER NOT NULL,
        ayah_number INTEGER NOT NULL,
        text_ar TEXT NOT NULL,
        page INTEGER,
        juz INTEGER,
        FOREIGN KEY (surah_id) REFERENCES surahs (id)
      )
    ''');
    batch.execute('''
      CREATE TABLE last_read (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        surah_id INTEGER NOT NULL,
        ayah_number INTEGER NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // --- Tafsir --------------------------------------------------------
    batch.execute('''
      CREATE TABLE tafsir_books (
        id INTEGER PRIMARY KEY,
        name_ar TEXT NOT NULL,
        author_ar TEXT
      )
    ''');
    batch.execute('''
      CREATE TABLE tafsir_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER NOT NULL,
        surah_id INTEGER NOT NULL,
        ayah_number INTEGER NOT NULL,
        text_ar TEXT NOT NULL,
        FOREIGN KEY (book_id) REFERENCES tafsir_books (id)
      )
    ''');

    // --- Hadith ----------------------------------------------------------
    batch.execute('''
      CREATE TABLE hadith_collections (
        id INTEGER PRIMARY KEY,
        name_ar TEXT NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE hadiths (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        collection_id INTEGER NOT NULL,
        category TEXT,
        narrator TEXT,
        text_ar TEXT NOT NULL,
        grading TEXT,
        FOREIGN KEY (collection_id) REFERENCES hadith_collections (id)
      )
    ''');

    // --- Islamic stories --------------------------------------------------
    batch.execute('''
      CREATE TABLE stories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title_ar TEXT NOT NULL,
        image_path TEXT,
        content_ar TEXT NOT NULL,
        related_ayahs TEXT,
        related_hadiths TEXT,
        video_links TEXT
      )
    ''');

    // --- Audio recitations -------------------------------------------------
    batch.execute('''
      CREATE TABLE reciters (
        id INTEGER PRIMARY KEY,
        name_ar TEXT NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE audio_tracks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reciter_id INTEGER NOT NULL,
        surah_id INTEGER NOT NULL,
        remote_url TEXT,
        local_path TEXT,
        is_downloaded INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (reciter_id) REFERENCES reciters (id)
      )
    ''');

    // --- Ruqyah ------------------------------------------------------------
    batch.execute('''
      CREATE TABLE ruqyah_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title_ar TEXT NOT NULL,
        text_ar TEXT NOT NULL,
        audio_local_path TEXT,
        audio_remote_url TEXT
      )
    ''');

    // --- 99 Names of Allah ---------------------------------------------
    batch.execute('''
      CREATE TABLE names_of_allah (
        id INTEGER PRIMARY KEY,
        name_ar TEXT NOT NULL,
        meaning_ar TEXT NOT NULL,
        explanation_ar TEXT NOT NULL,
        evidence_ar TEXT NOT NULL,
        benefits_ar TEXT NOT NULL
      )
    ''');

    // --- Favorites (polymorphic: one table for every favoritable type) ---
    batch.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_type TEXT NOT NULL,
        item_id TEXT NOT NULL,
        title_ar TEXT NOT NULL,
        snippet_ar TEXT,
        created_at TEXT NOT NULL,
        UNIQUE (item_type, item_id)
      )
    ''');

    await batch.commit(noResult: true);
  }

  Future<void> clearAllCachedData() async {
    final db = await database;
    final batch = db.batch();
    for (final table in [
      'ayahs',
      'tafsir_entries',
      'hadiths',
      'stories',
      'audio_tracks',
      'ruqyah_items',
    ]) {
      batch.delete(table);
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
