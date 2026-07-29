import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/favorite_item.dart';

/// All persistence logic for favorites lives here — screens/providers never
/// talk to SQLite directly (single responsibility + testability).
class FavoritesRepository {
  FavoritesRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<FavoriteItem>> getAll({FavoriteType? filterType}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'favorites',
      where: filterType != null ? 'item_type = ?' : null,
      whereArgs: filterType != null ? [filterType.name] : null,
      orderBy: 'created_at DESC',
    );
    return rows.map(FavoriteItem.fromMap).toList();
  }

  Future<bool> isFavorite(FavoriteType type, String itemId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'favorites',
      where: 'item_type = ? AND item_id = ?',
      whereArgs: [type.name, itemId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> add(FavoriteItem item) async {
    final db = await _dbHelper.database;
    await db.insert('favorites', item.toMap());
  }

  Future<void> remove(FavoriteType type, String itemId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'favorites',
      where: 'item_type = ? AND item_id = ?',
      whereArgs: [type.name, itemId],
    );
  }

  Future<void> toggle(FavoriteItem item) async {
    final exists = await isFavorite(item.type, item.itemId);
    if (exists) {
      await remove(item.type, item.itemId);
    } else {
      await add(item);
    }
  }

  /// Exports every favorite as a JSON string — powers Settings ->
  /// "نسخ احتياطي للمفضلة" so users can back up / move their data manually
  /// without any server, keeping the app fully offline-capable.
  Future<String> exportAsJson() async {
    final items = await getAll();
    return jsonEncode(items.map((e) => e.toMap()).toList());
  }

  /// Restores favorites from a previously exported JSON string.
  /// Existing favorites are preserved; duplicates are ignored via the
  /// UNIQUE(item_type, item_id) constraint on the favorites table.
  Future<int> restoreFromJson(String json) async {
    final db = await _dbHelper.database;
    final List<dynamic> decoded = jsonDecode(json) as List<dynamic>;
    var restored = 0;
    for (final raw in decoded) {
      final map = Map<String, Object?>.from(raw as Map);
      map.remove('id');
      final inserted = await db.insert(
        'favorites',
        map,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      if (inserted != 0) restored++;
    }
    return restored;
  }
}
