import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/name_of_allah.dart';

/// Offline-first repository: seeds the `names_of_allah` table once from
/// the bundled asset on first launch, then always reads from SQLite.
/// This is the same pattern every other feature repository follows
/// (Quran, Hadith, Tafsir, Stories) so content works with zero connectivity.
class NamesRepository {
  NamesRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;
  static const _assetPath = 'assets/data/names_of_allah.json';

  Future<void> _seedIfEmpty(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM names_of_allah'),
    );
    if (count != null && count > 0) return;

    final raw = await rootBundle.loadString(_assetPath);
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    final batch = db.batch();
    for (final entry in decoded) {
      final map = Map<String, Object?>.from(entry as Map);
      batch.insert('names_of_allah', map, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<NameOfAllah>> getAll() async {
    final db = await _dbHelper.database;
    await _seedIfEmpty(db);
    final rows = await db.query('names_of_allah', orderBy: 'id ASC');
    return rows.map(NameOfAllah.fromMap).toList();
  }

  Future<List<NameOfAllah>> search(String query) async {
    final db = await _dbHelper.database;
    await _seedIfEmpty(db);
    final rows = await db.query(
      'names_of_allah',
      where: 'name_ar LIKE ? OR meaning_ar LIKE ? OR explanation_ar LIKE ?',
      whereArgs: List.filled(3, '%$query%'),
      orderBy: 'id ASC',
    );
    return rows.map(NameOfAllah.fromMap).toList();
  }
}
