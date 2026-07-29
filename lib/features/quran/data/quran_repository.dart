import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/quran_models.dart';

/// Offline-first Quran repository.
///
/// Seeding strategy: `assets/data/surahs.json` ships the complete 114-surah
/// index (always available), while `assets/data/ayahs_sample.json` ships a
/// small set of complete surahs as a genuine working starter dataset.
///
/// To ship the complete Mus'haf text, replace/extend `ayahs_sample.json`
/// (or point `_ayahsAssetPath` at a full `ayahs_full.json`) with a verified
/// Quran-text dataset of your choosing and re-seed — no code changes are
/// required elsewhere, since every screen reads exclusively from SQLite.
class QuranRepository {
  QuranRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;
  static const _surahsAssetPath = 'assets/data/surahs.json';
  static const _ayahsAssetPath = 'assets/data/ayahs_sample.json';

  Future<void> _seedIfEmpty(Database db) async {
    final surahCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM surahs'),
    );
    if (surahCount != null && surahCount > 0) return;

    final surahsRaw = await rootBundle.loadString(_surahsAssetPath);
    final List<dynamic> surahsDecoded = jsonDecode(surahsRaw) as List<dynamic>;
    final ayahsRaw = await rootBundle.loadString(_ayahsAssetPath);
    final List<dynamic> ayahsDecoded = jsonDecode(ayahsRaw) as List<dynamic>;

    final batch = db.batch();
    for (final entry in surahsDecoded) {
      batch.insert('surahs', Map<String, Object?>.from(entry as Map),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final entry in ayahsDecoded) {
      batch.insert('ayahs', Map<String, Object?>.from(entry as Map),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Surah>> getAllSurahs() async {
    final db = await _dbHelper.database;
    await _seedIfEmpty(db);
    final rows = await db.query('surahs', orderBy: 'id ASC');
    return rows.map(Surah.fromMap).toList();
  }

  Future<List<Surah>> searchSurahs(String query) async {
    final db = await _dbHelper.database;
    await _seedIfEmpty(db);
    final rows = await db.query(
      'surahs',
      where: 'name_ar LIKE ? OR name_en LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'id ASC',
    );
    return rows.map(Surah.fromMap).toList();
  }

  Future<List<Ayah>> getAyahsForSurah(int surahId) async {
    final db = await _dbHelper.database;
    await _seedIfEmpty(db);
    final rows = await db.query(
      'ayahs',
      where: 'surah_id = ?',
      whereArgs: [surahId],
      orderBy: 'ayah_number ASC',
    );
    return rows.map(Ayah.fromMap).toList();
  }

  /// Full-text search across every seeded ayah (word/phrase search).
  Future<List<Ayah>> searchAyahs(String query) async {
    final db = await _dbHelper.database;
    await _seedIfEmpty(db);
    final rows = await db.query(
      'ayahs',
      where: 'text_ar LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'surah_id ASC, ayah_number ASC',
    );
    return rows.map(Ayah.fromMap).toList();
  }

  Future<void> saveLastRead(int surahId, int ayahNumber) async {
    final db = await _dbHelper.database;
    await db.insert(
      'last_read',
      {
        'id': 1,
        'surah_id': surahId,
        'ayah_number': ayahNumber,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<LastRead?> getLastRead() async {
    final db = await _dbHelper.database;
    final rows = await db.query('last_read', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return LastRead.fromMap(rows.first);
  }
}
